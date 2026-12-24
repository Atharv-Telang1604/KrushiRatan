"""Clean the five Krushi Ratan datasets and merge them into one knowledge base.

Input:  data/raw/*.csv   (Darshana, Agni-Purana, Bhumi Geeta, Kavach-Mantra Granth, Bhumi Poshak Granth)
Output: data/kb.json     (one list of records with a shared shape)

Run:  python build_kb.py
"""
from __future__ import annotations

import csv
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
RAW = HERE / "data" / "raw"
OUT = HERE / "data" / "kb.json"

ID_PREFIX = {"darshana": "DA", "agni_purana": "AP", "bhumi_geeta": "BG", "kavach": "KM", "bhumi_poshak": "BP"}

DATASETS = {
    "darshana": ("darshana.csv", "Darshana", "Traditional farming systems"),
    "agni_purana": ("agni_purana.csv", "Agni-Purana", "Practices with modern sensor integration"),
    "bhumi_geeta": ("bhumi_geeta.csv", "Bhumi Geeta", "Soil testing methods"),
    "kavach": ("kavach_mantra_granth.csv", "Kavach-Mantra Granth", "Pest and disease remedies"),
    "bhumi_poshak": ("bhumi_poshak_granth.csv", "Bhumi Poshak Granth", "Soil nutrition remedies"),
}

# Excel turned source ranges such as "2-4" into dates. Put them back.
_EXCEL_DATES = {
    "Jan": 1, "Feb": 2, "Mar": 3, "Apr": 4, "May": 5, "Jun": 6,
    "Jul": 7, "Aug": 8, "Sep": 9, "Oct": 10, "Nov": 11, "Dec": 12,
}


def fix_source(s: str) -> str:
    m = re.fullmatch(r"(\d{1,2})-([A-Z][a-z]{2})", s.strip())
    if m and m.group(2) in _EXCEL_DATES:
        return f"{int(m.group(1))}-{_EXCEL_DATES[m.group(2)]}"
    return s.strip()


def clean(s: str | None) -> str:
    """Strip LaTeX leftovers, stray spacing and quote noise from a cell."""
    if not s:
        return ""
    s = s.replace("\u00a0", " ")
    s = re.sub(r"\\text\{([^}]*)\}", r"\1", s)
    s = re.sub(r"\^\{\\circ\}", "°", s)
    s = s.replace("\\circ", "°").replace("\\mu", "µ").replace("\\times", "×").replace("\\cdot", "·")
    s = s.replace("\\%", "%")
    s = re.sub(r"[_^]?\{(\d+)\}", r"\1", s)          # ${2}  _{4}  ^{-3}
    s = re.sub(r"\^\{?(-?\d+)\}?", r"\1", s)
    s = s.replace("$", "")
    s = s.replace("\\", "")
    s = s.replace("--", "–")
    s = re.sub(r"\s+", " ", s).strip()
    s = re.sub(r"\s+([,.;:)])", r"\1", s)
    s = re.sub(r"\(\s+", "(", s)
    # Chemical formulas written with spaces between parts, e.g. "K 2 Cr 2 O 7" -> "K2Cr2O7"
    s = re.sub(r"\b([A-Z][a-z]?) (\d) (?=[A-Z])", r"\1\2", s)
    s = re.sub(r"\b([A-Z][a-z]?) (\d)\b", r"\1\2", s)
    s = re.sub(r"(?<=[A-Z]) (\d)\b", r"\1", s)            # "FeSO 4" -> "FeSO4"
    return s


def steps(s: str) -> list[str]:
    """Split '1. Do this 2. Then that' (the first number is often missing) into a list."""
    s = clean(s)
    parts = re.split(r"\s*(?:^|(?<=[.;)])|(?<=\w))\s*(?=\b\d{1,2}\.\s)", s)
    out = []
    for p in parts:
        p = re.sub(r"^\d{1,2}\.\s*", "", p).strip()
        if p:
            out.append(p)
    return out if len(out) > 1 else ([s] if s else [])


def split_name(raw: str) -> tuple[str, str]:
    """'Zabo (or Ruza / Rüza)' -> ('Zabo', 'or Ruza / Rüza')."""
    raw = clean(raw)
    m = re.match(r"^(.*?)\s*\((.*)\)\s*$", raw)
    if m:
        return m.group(1).strip(), m.group(2).strip()
    return raw, ""


def first_sentence(s: str, limit: int = 180) -> str:
    s = clean(s)
    m = re.match(r"(.+?[.!?])(\s|$)", s)
    out = m.group(1) if m else s
    if len(out) > limit:
        out = out[: limit - 1].rsplit(" ", 1)[0] + "…"
    return out


# --- category for the farming-system datasets -------------------------------------------------
_CATEGORY_RULES = [
    ("pest", r"citrus ant|oecophylla|dashparni|bio-pesticide|kashayam"),
    ("water", r"qanat|kariz|foggara|tanka|kund|bawari|jhalara|step well|zing|kuhl|khadin|ahar|spate|"
              r"bamboo drip|zabo|ruza|subak|waru|camellones|fanya|soil bund|konso|zai|tassa|ghout"),
    ("nutrient", r"dark earth|terra preta|natural farming|shizen|rishi kheti|h[uü]gelkultur|rabbing|legume|"
             r"alley|green manure|jeevamrut|beejamrit|kunapajala|nutrient sources|masoli|vrikshayurveda"),
]


def system_category(text: str) -> str:
    t = text.lower()
    for cat, pat in _CATEGORY_RULES:
        if re.search(pat, t):
            return cat
    return "system"  # integrated farming systems: chinampa, satoyama, rice-fish, agroforestry...


# --- safety notes added to every record that needs one ---------------------------------------------
_SAFETY = [
    (r"tobacco|nicotine",
     "Nicotine (tobacco) is poisonous to people and animals. Wear gloves and a mask, keep the brew away "
     "from children, and do not spray leafy vegetables close to harvest."),
    (r"datura|nerium|aak\b|jatropa|jatropha",
     "Datura, Nerium (kaner), Aak and Jatropha are poisonous plants. Handle them with gloves, wash hands "
     "afterwards and store the brew away from children and animals."),
    (r"kunapajala|kunapa|animal remains|flesh|marrow|bone marrow|animal waste|fish waste",
     "Fermenting animal remains can breed harmful germs. Use a sealed pot away from homes and drinking "
     "water, wear gloves, and do not spray on produce close to harvest."),
    (r"dichromate|sulphuric|sulfuric|h2so4|hcl|hydrochloric|ferrous sulphate|feso4|sodium fluoride|naf\b",
     "Uses hazardous laboratory chemicals. Only for a soil lab with trained staff and protective equipment."),
    (r"taste the|taste,|tasting",
     "Do not taste soil or soil water: it can contain germs, pesticide residues or heavy metals."),
    (r"chili|chilli|capsaicin|garlic|ginger",
     "Chilli and garlic brews sting the eyes and skin. Wear gloves, glasses and full sleeves when spraying."),
]

# Rows not shown to farmers. They stay in the data file for the research team.
_HIDE = {
    ("bhumi_geeta", "Diagnostic Ritualistic Observation"):
        "Not a soil test: it describes a confidential toxicity ritual with no measurable result.",
}


def safety_for(text: str) -> list[str]:
    t = text.lower()
    return [note for pat, note in _SAFETY if re.search(pat, t)]


def section(title: str, value, kind: str = "text"):
    if isinstance(value, list):
        value = [v for v in value if v]
        if not value:
            return None
        return {"title": title, "kind": "list", "items": value}
    value = clean(value)
    if not value or value.lower() == "not in source":
        return None
    return {"title": title, "kind": kind, "text": value}


def read_rows(file: str) -> list[dict]:
    with open(RAW / file, newline="", encoding="utf-8-sig") as f:
        rows = list(csv.DictReader(f))
    return [r for r in rows if any((v or "").strip() for v in r.values())]


def build() -> list[dict]:
    records: list[dict] = []

    def add(ds: str, n: int, **rec):
        name = rec["name"]
        rec["sections"] = [s for s in rec["sections"] if s]
        hidden = _HIDE.get((ds, name))
        blob = " ".join(
            [name, rec.get("aka", "")]
            + [s.get("text", "") if s["kind"] != "list" else " ".join(s["items"]) for s in rec["sections"]]
        )
        rec.update(
            id=f"{ID_PREFIX[ds]}-{n:03d}",
            dataset=ds,
            dataset_name=DATASETS[ds][1],
            safety=safety_for(blob),
            review_status="pending_agronomist_review",
            visible=hidden is None,
        )
        if hidden:
            rec["hidden_reason"] = hidden
        records.append(rec)

    for n, r in enumerate(read_rows(DATASETS["darshana"][0]), 1):
        name, aka = split_name(r["Practice Name"])
        add("darshana", n, name=name, aka=aka,
            category=system_category(name + " " + aka + " " + r["Core Methodology"]),
            origin=clean(r["Origin/Location"]),
            summary=first_sentence(r["Key Benefits"]),
            sections=[
                section("How it works", r["Core Methodology"]),
                section("Benefits", r["Key Benefits"]),
                section("Reported impact", r["Nutritional/Environmental Impact"]),
                section("Why it matters today", r["Modern Relevance"]),
            ],
            sources=fix_source(r["Source"]))

    for n, r in enumerate(read_rows(DATASETS["agni_purana"][0]), 1):
        name, aka = split_name(r["Traditional Knowledge and Practice"])
        add("agni_purana", n, name=name, aka=aka,
            category=system_category(name + " " + aka + " " + r["Steps to Do and Apply"]),
            origin=clean(r["Geographic/Regional Context"]),
            summary=first_sentence(r["Expected Results"]),
            sections=[
                section("Steps", steps(r["Steps to Do and Apply"])),
                section("What you need", r["Requirements and Modalities"]),
                section("Expected results", r["Expected Results"]),
                section("Modern sensors and AI", r["Modern Scientific/Sensor Integration"]),
                section("Sustainability", r["Sustainability and FAIR Compliance (Inferred)"]),
            ],
            sources=fix_source(r["Source"]))

    for n, r in enumerate(read_rows(DATASETS["bhumi_geeta"][0]), 1):
        name = clean(r["DIY Soil Testing Methods"])
        if not name:
            continue
        add("bhumi_geeta", n, name=name, aka="", category="soil_test",
            origin="",
            elements=clean(r["Element In soil name"]),
            summary=first_sentence("Measures " + clean(r["Element In soil name"]) + "."),
            sections=[
                section("Measures", r["Element In soil name"]),
                section("You need", r["Ingredients Req"]),
                section("Steps", steps(r["Steps to apply that methods nowadays smartly"])),
                section("Reading the result", r["Results Calibration"]),
                section("Normal range", r["Value Calibration range"]),
                section("Take care", r["What Things to take care"]),
            ],
            sources=fix_source(r["Source"]))

    for n, r in enumerate(read_rows(DATASETS["kavach"][0]), 1):
        kind = clean(r["Type"]).lower()
        add("kavach", n, name=clean(r["Technique_Name"]), aka="",
            category="disease" if kind == "disease" else "pest",
            problem=clean(r["Problem_Name"]), problem_type=kind,
            urgency=clean(r["Urgency"]).replace("_", " "),
            origin=clean(r["Source_Origin"]),
            summary=first_sentence(r["Core_Principle"]),
            sections=[
                section("Problem", r["Problem_Name"]),
                section("How it works", r["Core_Principle"]),
                section("Ingredients", r["Ingredients"]),
                section("How to make", r["Preparation_Method"]),
                section("How to apply", r["Application_Method"]),
                section("Chemical it can replace", r["Equivalent_Inorganic_Solution"]),
            ],
            sources=fix_source(r["Source"]))

    for n, r in enumerate(read_rows(DATASETS["bhumi_poshak"][0]), 1):
        name, aka = split_name(r["Technique_Name"])
        add("bhumi_poshak", n, name=name, aka=aka, category="nutrient",
            deficiency=clean(r["Deficiency_Corrected"]),
            origin=clean(r["Source_Origin"]),
            summary=first_sentence(r["Core_Principle"]),
            sections=[
                section("Fixes", r["Deficiency_Corrected"]),
                section("Steps", steps(r["Steps to Do"])),
                section("How it works", r["Core_Principle"]),
                section("Ingredients", r["Ingredients"]),
                section("How to make", r["Preparation_Method"]),
                section("How to apply", r["Application_Method."]),
            ],
            sources=fix_source(r["Source"]))

    return records


if __name__ == "__main__":
    kb = build()
    ids = [r["id"] for r in kb]
    assert len(ids) == len(set(ids)), "duplicate record ids"
    OUT.write_text(json.dumps(kb, ensure_ascii=False, indent=1), encoding="utf-8")
    by = {}
    for r in kb:
        by.setdefault(r["dataset"], 0)
        by[r["dataset"]] += 1
    print(f"wrote {len(kb)} records to {OUT.relative_to(HERE)}: {by}")
    print("hidden:", [r["name"] for r in kb if not r["visible"]])
