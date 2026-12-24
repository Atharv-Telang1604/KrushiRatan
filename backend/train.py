"""Train and evaluate the Krushi Ratan retrieval model.

  python build_kb.py   # clean the CSVs -> data/kb.json
  python train.py      # train -> model/krushi_search.joblib, model/metrics.json, web model export

Evaluation
  1. Category accuracy, leave-one-out: each practice's name + summary is used as a question
     with that practice removed; the k nearest others must vote for its category.
  2. Farmer questions: hand-written questions (English, Marathi, Hindi) with the practices
     that should come back. We report top-1 and top-3 hit rates.
"""
from __future__ import annotations

import json
from collections import Counter
from pathlib import Path

import joblib

from krushi_model import CATEGORIES, KrushiSearch, export_web_model

HERE = Path(__file__).resolve().parent
KB = HERE / "data" / "kb.json"
MODEL_DIR = HERE / "model"
WEB_MODEL_DIR = HERE.parent / "web" / "src" / "model"

# (question, words that must appear in the name of an acceptable answer)
FARMER_QUESTIONS: list[tuple[str, list[str]]] = [
    ("How do I control aphids on my chilli?", ["Neemastra", "Dashparni"]),
    ("mirchi var mava aala aahe", ["Neemastra", "Dashparni"]),
    ("kapas me safed makhi", ["Tobacco", "Neemastra", "Dashparni"]),
    ("draksha var bhuri", ["Milk-Asafoetida"]),
    ("मिरचीवर मावा आला आहे, काय करू?", ["Neemastra", "Dashparni"]),
    ("कपास में सफ़ेद मक्खी लगी है", ["Tobacco", "Neemastra", "Dashparni"]),
    ("whitefly on cotton leaves", ["Tobacco", "Neemastra", "Dashparni"]),
    ("worms making holes in stem of brinjal", ["Agniastra", "Brahmastra"]),
    ("उसात खोडकिडा", ["Agniastra", "Brahmastra"]),
    ("white cottony insects mealybugs on guava", ["Oil-based"]),
    ("white powder on grape leaves", ["Milk-Asafoetida"]),
    ("भुरी रोग द्राक्ष", ["Milk-Asafoetida"]),
    ("downy mildew in cucumber", ["Buttermilk"]),
    ("orange rust spots on wheat", ["Mustard"]),
    ("early blight on tomato", ["Kunapajala"]),
    ("root knot nematodes in tomato roots", ["Neem Cake"]),
    ("my soil lacks nitrogen", ["Green Manur", "Crop Rotation", "Biofertilizer", "Jeevamrut", "Kunapajala",
                                "Panchagavya", "Legume"]),
    ("पिवळी पाने नत्राची कमतरता", ["Green Manur", "Crop Rotation", "Biofertilizer", "Jeevamrut", "Panchagavya",
                                  "Kunapajala", "Legume"]),
    ("phosphorus deficiency natural fix", ["Phosphocompost", "Water Soluble", "Bone Meal"]),
    ("potash for banana from ash", ["Tobacco Stick", "Ash"]),
    ("zinc and iron deficiency", ["Micronutrient", "Kunapajala", "Medicated Fumigation"]),
    ("calcium from eggshells", ["Water Soluble", "Water-Soluble Calcium"]),
    ("how to make jeevamrut", ["Jeevamrut", "Jivamrit"]),
    ("जीवामृत कसे बनवायचे", ["Jeevamrut", "Jivamrit"]),
    ("panchagavya spray", ["Panchagavya"]),
    ("how to check soil pH at home", ["pH"]),
    ("माती परीक्षण घरी कसे करायचे सामू", ["pH", "Jar Test"]),
    ("is my soil salty", ["Electrical Conductivity"]),
    ("soil texture sand silt clay test", ["Jar Test", "Bouyoucos", "Finger"]),
    ("organic carbon test", ["Walkley", "NIR"]),
    ("soil health card", ["Soil Health Card"]),
    ("micronutrient zinc iron test lab", ["DTPA"]),
    ("save rain water in desert", ["Tanka", "Khadin", "Zai", "Za", "Qanat", "Bawari"]),
    ("पावसाचे पाणी साठवण", ["Tanka", "Khadin", "Zabo", "Bawari", "Ahar"]),
    ("farming on steep hill slopes without erosion", ["Konso", "Fanya", "Zabo", "Hani", "Apatani"]),
    ("frost damage to potato at high altitude", ["Waru"]),
    ("flood water for paddy irrigation", ["Ahar", "Spate", "Subak"]),
    ("rice and fish together", ["Apatani", "Pokkali", "Zabo", "Rice-Fish", "Aigamo", "Mulberry"]),
    ("biochar for poor acidic soil", ["Dark Earth"]),
    ("drip irrigation with bamboo", ["Bamboo Drip"]),
    ("no till natural farming fukuoka", ["Natural Farming"]),
    ("growing maize beans and squash together", ["Three Sisters"]),
    ("ducks in rice field to control weeds", ["Aigamo", "Rice-Duck"]),
]


def hit(results, wanted) -> bool:
    return any(w.lower() in r["name"].lower() for r, _ in results for w in wanted)


def main():
    records = json.loads(KB.read_text(encoding="utf-8"))
    model = KrushiSearch(records)
    n = len(model.visible)
    print(f"trained on {n} practices, vocabulary {len(model.vectorizer.vocabulary_)} terms")

    # 1. leave-one-out category accuracy
    correct, per_cat, confusion = 0, Counter(), Counter()
    for i, r in enumerate(model.visible):
        pred, _ = model.classify(f"{r['name']} {r.get('problem', '')} {r['summary']}", exclude=i)
        ok = pred == r["category"]
        correct += ok
        per_cat[(r["category"], ok)] += 1
        if not ok:
            confusion[(r["category"], pred)] += 1
    loo = correct / n
    by_cat = {c: round(per_cat[(c, True)] / max(1, per_cat[(c, True)] + per_cat[(c, False)]), 3)
              for c in CATEGORIES}

    # 2. farmer questions
    t1 = t3 = 0
    misses = []
    for q, wanted in FARMER_QUESTIONS:
        res = model.search(q, top=3)
        t1 += hit(res[:1], wanted)
        ok3 = hit(res, wanted)
        t3 += ok3
        if not ok3:
            misses.append({"question": q, "wanted": wanted, "got": [r["name"] for r, _ in res]})
    nq = len(FARMER_QUESTIONS)

    metrics = {
        "practices": n,
        "vocabulary": len(model.vectorizer.vocabulary_),
        "category_accuracy_leave_one_out": round(loo, 3),
        "category_accuracy_by_class": by_cat,
        "top_confusions": [{"true": a, "predicted": b, "count": c} for (a, b), c in confusion.most_common(5)],
        "farmer_questions": nq,
        "farmer_top1": round(t1 / nq, 3),
        "farmer_top3": round(t3 / nq, 3),
        "farmer_misses": misses,
    }
    print(json.dumps({k: v for k, v in metrics.items() if k != "farmer_misses"}, indent=1))
    for m in misses:
        print("MISS:", m)

    MODEL_DIR.mkdir(exist_ok=True)
    joblib.dump(model, MODEL_DIR / "krushi_search.joblib")
    (MODEL_DIR / "metrics.json").write_text(json.dumps(metrics, ensure_ascii=False, indent=1), encoding="utf-8")

    WEB_MODEL_DIR.mkdir(parents=True, exist_ok=True)
    (WEB_MODEL_DIR / "model.json").write_text(json.dumps(export_web_model(model), ensure_ascii=False,
                                                         separators=(",", ":")), encoding="utf-8")
    kb_web = [{k: v for k, v in r.items() if k not in ("visible", "hidden_reason")} for r in model.visible]
    (WEB_MODEL_DIR / "kb.json").write_text(json.dumps(kb_web, ensure_ascii=False, separators=(",", ":")),
                                           encoding="utf-8")
    (WEB_MODEL_DIR / "metrics.json").write_text(json.dumps(
        {k: v for k, v in metrics.items() if k != "farmer_misses"}, separators=(",", ":")), encoding="utf-8")
    print("saved model/ and web/src/model/")


if __name__ == "__main__":
    main()
