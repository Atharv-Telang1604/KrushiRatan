"""Krushi Ratan retrieval model.

A TF-IDF model trained on the merged knowledge base (data/kb.json). Given a farmer's question
(English, or Marathi/Hindi farm words, which the glossary maps to English terms) it:

  * ranks every practice by cosine similarity,
  * predicts the question's category (pest, disease, nutrient, soil test, water, soil, system)
    by a similarity-weighted vote of the nearest practices (k-nearest neighbours),
  * writes a short extractive answer from the best practice.

The website runs the same maths in JavaScript on an exported copy of the model
(see export_web_model), so the demo works with or without this server.
"""
from __future__ import annotations

import math
import re
import unicodedata
from dataclasses import dataclass, field

import numpy as np
from sklearn.feature_extraction.text import ENGLISH_STOP_WORDS, TfidfVectorizer

CATEGORIES = {
    "pest": "Pest control",
    "disease": "Plant disease",
    "nutrient": "Soil health and nutrition",
    "soil_test": "Soil testing",
    "water": "Water management",
    "system": "Farming system",
}

# Farmer words in Marathi, Hindi and plain English -> terms used in the datasets.
GLOSSARY: dict[str, str] = {
    # pests
    "मावा": "aphids", "माहू": "aphids", "चेपा": "aphids", "aphid": "aphids",
    "पांढरी माशी": "whitefly", "सफेद मक्खी": "whitefly", "सफ़ेद मक्खी": "whitefly", "white fly": "whitefly",
    "खोडकिडा": "stem borer", "खोड किडा": "stem borer", "तना छेदक": "stem borer", "छेदक": "stem borer",
    "अळी": "caterpillar larvae borer", "इल्ली": "caterpillar larvae borer", "सुंडी": "caterpillar larvae borer",
    "worm": "caterpillar larvae borer", "caterpillar": "caterpillar larvae borer", "holes in stem": "stem borer",
    "पिठ्या ढेकूण": "mealybugs", "मिलीबग": "mealybugs", "mealy bug": "mealybugs",
    "सूत्रकृमी": "nematodes", "सूत्रकृमि": "nematodes", "root knot": "nematodes", "गाठी": "nematodes",
    "कीड": "pest insects", "कीट": "pest insects", "किडे": "pest insects", "insect": "pest insects",
    "bugs": "pest insects", "sucking": "aphids whitefly sucking pests",
    "मुंग्या": "ants", "चींटी": "ants",
    # diseases
    "भुरी": "powdery mildew", "भुरा रोग": "powdery mildew", "चूर्णिल": "powdery mildew",
    "white powder": "powdery mildew", "powdery": "powdery mildew",
    "केवडा": "downy mildew", "मृदुरोमिल": "downy mildew", "downy": "downy mildew",
    "करपा": "blight", "झुलसा": "blight", "पानावर ठिपके": "blight leaf spots", "धब्बे": "blight leaf spots",
    "brown spots": "blight leaf spots", "spots": "blight leaf spots",
    "तांबेरा": "rust fungus", "गेरुआ": "rust fungus", "रतुआ": "rust fungus", "orange": "rust fungus",
    "बुरशी": "fungus fungal", "फफूंद": "fungus fungal", "fungal": "fungus fungal", "रोग": "disease",
    # nutrients
    "नत्र": "nitrogen", "नायट्रोजन": "nitrogen", "नाइट्रोजन": "nitrogen", "यूरिया": "nitrogen urea",
    "युरिया": "nitrogen urea", "yellow leaves": "nitrogen deficiency yellowing",
    "पिवळी पाने": "nitrogen deficiency yellowing", "पीली पत्तियां": "nitrogen deficiency yellowing",
    "स्फुरद": "phosphorus", "फॉस्फरस": "phosphorus", "फास्फोरस": "phosphorus", "phosphate": "phosphorus",
    "पालाश": "potassium", "पोटॅश": "potassium", "पोटाश": "potassium", "potash": "potassium",
    "जस्त": "zinc", "झिंक": "zinc", "जिंक": "zinc", "लोह": "iron", "लोहा": "iron", "कॅल्शियम": "calcium",
    "खत": "fertilizer manure nutrients", "खाद": "fertilizer manure nutrients", "fertiliser": "fertilizer",
    "शेणखत": "farmyard manure", "गोबर": "cow dung", "शेण": "cow dung", "गोमूत्र": "cow urine",
    "कंपोस्ट": "compost", "जीवामृत": "jeevamrutham", "jeevamrut": "jeevamrutham", "jivamrut": "jeevamrutham",
    "पंचगव्य": "panchagavya", "बीजामृत": "beejamrit", "कुणपजल": "kunapajala",
    # soil and testing
    "माती": "soil", "मिट्टी": "soil", "जमीन": "soil land", "ज़मीन": "soil land",
    "माती परीक्षण": "soil test testing", "मिट्टी परीक्षण": "soil test testing", "मिट्टी जांच": "soil test testing",
    "check soil": "soil test testing", "test my soil": "soil test testing", "test soil": "soil test testing",
    "सामू": "ph acidity alkalinity", "पीएच": "ph acidity alkalinity", "आम्ल": "acidic ph", "acid soil": "acidic ph",
    "खारट": "salinity saline salts", "क्षार": "salinity saline salts", "खारी": "salinity saline salts",
    "salty": "salinity saline salts", "पोत": "soil texture", "texture": "soil texture",
    "सेंद्रिय कर्ब": "organic carbon", "जैविक कार्बन": "organic carbon", "carbon": "organic carbon",
    "health card": "soil health card",
    # water and climate
    "पाणी": "water irrigation", "पानी": "water irrigation", "सिंचन": "irrigation", "सिंचाई": "irrigation",
    "दुष्काळ": "drought dry arid", "सूखा": "drought dry arid", "कोरडवाहू": "drought dry arid rainfed",
    "पाऊस": "rain rainwater harvesting", "बारिश": "rain rainwater harvesting", "वर्षा": "rain rainwater harvesting",
    "पूर": "flood", "बाढ़": "flood", "बाढ": "flood", "दंव": "frost", "पाला": "frost",
    "विहीर": "well groundwater", "कुआं": "well groundwater", "डोंगर": "hill slope terrace", "पहाड़": "hill slope terrace",
    "slope": "hill slope terrace erosion", "धूप": "erosion", "erosion": "soil erosion runoff",
    # crops and systems
    "भात": "rice paddy", "धान": "rice paddy", "मासे": "fish", "मछली": "fish", "बियाणे": "seed", "बीज": "seed",
    "पीक फेरपालट": "crop rotation", "फसल चक्र": "crop rotation", "मिश्र पीक": "mixed cropping intercropping",
    "मल्चिंग": "mulching", "आच्छादन": "mulching",
    "साठवण": "storage harvesting tank cistern", "साठवा": "storage harvesting tank cistern",
    "जमा": "storage harvesting tank", "store water": "storage harvesting tank cistern",
    "save water": "storage harvesting tank cistern conservation",
    # spellings and chemical symbols used in the datasets
    "phosphorus": "phosphorus phosphorous", "zinc": "zinc zn", "iron": "iron fe", "copper": "copper cu",
    "manganese": "manganese mn", "boron": "boron", "deficiency": "deficiency corrected",
    "micronutrient": "micronutrients", "lab": "laboratory extraction spectrophotometer",
    # Marathi and Hindi words typed in English letters, as farmers often do on phones
    "mava": "aphids", "mawa": "aphids", "maava": "aphids", "mahu": "aphids", "chepa": "aphids",
    "pandhari mashi": "whitefly", "safed makhi": "whitefly", "safed makkhi": "whitefly",
    "khodkida": "stem borer", "khod kida": "stem borer", "illi": "caterpillar larvae borer",
    "sundi": "caterpillar larvae borer", "kida": "pest insects", "keeda": "pest insects", "keede": "pest insects",
    "mealybug": "mealybugs", "pithya dhekun": "mealybugs", "sutrakrumi": "nematodes",
    "bhuri": "powdery mildew", "kevda": "downy mildew", "karpa": "blight", "jhulsa": "blight",
    "tambera": "rust fungus", "gerua": "rust fungus", "burshi": "fungus fungal", "phaphund": "fungus fungal",
    "natra": "nitrogen", "sfurad": "phosphorus", "palash": "potassium", "jast": "zinc",
    "khat": "fertilizer manure nutrients", "khad": "fertilizer manure nutrients", "shenkhat": "farmyard manure",
    "gobar": "cow dung", "gomutra": "cow urine", "jeevamrit": "jeevamrutham", "panchagavya": "panchagavya",
    "mati": "soil", "maati": "soil", "mitti": "soil", "jamin": "soil land", "zameen": "soil land",
    "mati parikshan": "soil test testing", "mitti jaanch": "soil test testing", "samu": "ph acidity alkalinity",
    "pani": "water irrigation", "paani": "water irrigation", "sinchan": "irrigation", "sinchai": "irrigation",
    "dushkal": "drought dry arid", "sukha": "drought dry arid", "paus": "rain rainwater harvesting",
    "barish": "rain rainwater harvesting", "baarish": "rain rainwater harvesting",
}

_TOKEN = re.compile(r"[a-z0-9]{2,}")


def normalise(text: str) -> str:
    """Lowercase and drop accents (Hügelkultur -> hugelkultur, Zaï -> zai)."""
    text = unicodedata.normalize("NFKD", text.lower())
    return "".join(c for c in text if not unicodedata.combining(c))


def _in_question(word: str, low: str) -> bool:
    # English words must match whole words ("iron" is not in "environment");
    # Devanagari words match anywhere, so suffixes like मावाचा still count.
    if word.isascii():
        return re.search(r"\b" + re.escape(word) + r"\b", low) is not None
    return word in low


def expand_query(q: str) -> str:
    """Add the English dataset terms for any farmer word found in the question."""
    low = q.lower()
    extra = [en for word, en in GLOSSARY.items() if _in_question(word.lower(), low)]
    return q + (" " + " ".join(extra) if extra else "")


def record_text(r: dict) -> str:
    """The text the model learns from. Name and problem are repeated to weigh them more."""
    parts = [r["name"]] * 3 + [r.get("aka", "")] * 2
    parts += [r.get("problem", "")] * 3 + [r.get("deficiency", ""), r.get("elements", "")] * 2
    parts += [CATEGORIES.get(r["category"], "")] * 2 + [r.get("origin", ""), r.get("summary", "")]
    for s in r["sections"]:
        parts.append(" ".join(s["items"]) if s["kind"] == "list" else s["text"])
    return " ".join(p for p in parts if p)


def make_vectorizer() -> TfidfVectorizer:
    return TfidfVectorizer(
        preprocessor=normalise,
        token_pattern=_TOKEN.pattern,
        stop_words=sorted(ENGLISH_STOP_WORDS),
        ngram_range=(1, 2),
        sublinear_tf=True,
        min_df=1,
    )


@dataclass
class KrushiSearch:
    records: list[dict]
    k: int = 5
    vectorizer: TfidfVectorizer = field(default_factory=make_vectorizer)

    def __post_init__(self):
        self.visible = [r for r in self.records if r.get("visible", True)]
        self.matrix = self.vectorizer.fit_transform([record_text(r) for r in self.visible])

    # ---- core -----------------------------------------------------------------------------
    def scores(self, question: str) -> np.ndarray:
        qv = self.vectorizer.transform([expand_query(question)])
        return (self.matrix @ qv.T).toarray().ravel()

    def search(self, question: str, top: int = 5, category: str | None = None,
               exclude: int | None = None) -> list[tuple[dict, float]]:
        s = self.scores(question)
        if exclude is not None:
            s[exclude] = -1
        order = np.argsort(-s)
        out = []
        for i in order:
            if s[i] <= 0:
                break
            r = self.visible[i]
            if category and r["category"] != category:
                continue
            out.append((r, float(s[i])))
            if len(out) == top:
                break
        return out

    def classify(self, question: str, exclude: int | None = None) -> tuple[str | None, float]:
        """Similarity-weighted vote of the k nearest practices."""
        hits = self.search(question, top=self.k, exclude=exclude)
        if not hits:
            return None, 0.0
        votes: dict[str, float] = {}
        for r, sc in hits:
            votes[r["category"]] = votes.get(r["category"], 0.0) + sc
        cat = max(votes, key=votes.get)
        return cat, votes[cat] / sum(votes.values())

    def answer(self, question: str) -> dict:
        hits = self.search(question, top=5)
        cat, conf = self.classify(question)
        if not hits or hits[0][1] < 0.05:
            return {"found": False, "category": None, "confidence": 0.0, "answer": None, "results": []}
        best, score = hits[0]
        return {
            "found": True,
            "category": cat,
            "category_label": CATEGORIES.get(cat, cat),
            "confidence": round(conf, 3),
            "answer": compose_answer(best),
            "best_id": best["id"],
            "results": [{"id": r["id"], "name": r["name"], "category": r["category"],
                         "dataset_name": r["dataset_name"], "summary": r["summary"],
                         "score": round(s, 4)} for r, s in hits],
        }


def compose_answer(r: dict) -> str:
    """A short answer built only from the practice's own text (nothing invented)."""
    sec = {s["title"]: s for s in r["sections"]}
    lines = [f"{r['name']}" + (f" ({r['origin']})" if r.get("origin") else "") + f": {r['summary']}"]
    for title in ("Steps", "How to make", "How it works"):
        if title in sec:
            s = sec[title]
            body = s["items"][:3] if s["kind"] == "list" else [s["text"]]
            lines.append(("How: " if title != "How it works" else "") + " ".join(body))
            break
    if "How to apply" in sec:
        lines.append("Apply: " + sec["How to apply"]["text"])
    if r.get("safety"):
        lines.append("Safety: " + r["safety"][0])
    return "\n".join(lines)


def export_web_model(model: KrushiSearch) -> dict:
    """Everything the website needs to rank questions exactly like this model."""
    vocab = model.vectorizer.vocabulary_
    idf = model.vectorizer.idf_
    terms = sorted(vocab, key=vocab.get)
    m = model.matrix.tocsr()
    docs = []
    for i in range(m.shape[0]):
        row = m.getrow(i)
        docs.append([[int(j), round(float(v), 5)] for j, v in zip(row.indices, row.data)])
    return {
        "version": 1,
        "terms": terms,
        "idf": [round(float(x), 5) for x in idf],
        "stop_words": sorted(ENGLISH_STOP_WORDS),
        "glossary": GLOSSARY,
        "k": model.k,
        "doc_ids": [r["id"] for r in model.visible],
        "docs": docs,
    }


def sublinear(tf: int) -> float:
    return 1.0 + math.log(tf)
