# Krushi Ratan (कृषी रत्न)

Farming advisor built on five traditional-knowledge datasets, in Marathi, Hindi and English.

| Folder | What it is |
|---|---|
| `backend/` | Flask API + the trained search model |
| `web/` | Website in React Native (Expo, react-native-web). Also runs on Android/iOS with Expo. |
| `flutter_app/` | Earlier Flutter prototype (kept for reference) |

## The model

`backend/build_kb.py` cleans and merges the five datasets into `backend/data/kb.json`
(126 rows: Darshana 36, Agni-Purana 24, Bhumi Geeta 30, Kavach-Mantra Granth 11, Bhumi Poshak Granth 25).
Cleaning fixes Excel-mangled source ranges (`02-Apr` → `2-4`), LaTeX leftovers (`$10\text{kg}$` → `10kg`),
splits numbered steps into lists, adds safety notes (tobacco, poisonous plants, animal-remains ferments,
lab chemicals) and hides one row that is not a soil test.

`backend/train.py` trains a TF-IDF retrieval model (1–2 word terms) with a Marathi/Hindi farm-word
glossary, plus a k-nearest-neighbour topic classifier. Current results on 125 practices:

- Hand-written farmer questions (40, in English, Marathi and Hindi): **right practice first 87.5%**, in top 3 **95.0%**
- Topic (pest / disease / soil health and nutrition / soil test / water / farming system), leave-one-out: **69.6%**

There is no crop-photo model yet: that needs labelled leaf images, which these datasets do not contain.

The website carries an exported copy of the model (`web/src/model/`) and runs the same maths in
JavaScript, so it works offline and on static hosting. A parity check gives identical results on all 45 test questions.

## Run the backend

```bash
cd backend
python -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
python build_kb.py && python train.py
python app.py            # http://localhost:5000
pytest -q tests
```

Endpoints: `GET /api/health`, `/api/stats`, `/api/categories`, `/api/practices?q=&category=&dataset=`,
`/api/practices/<id>`, `/api/problems`, `/api/soil-tests`, `POST /api/ask {"question", "lang"}`.

## Run the website

```bash
cd web
npm install
npx expo start --web                       # development
npm run build:web                          # static site in web/dist (uses the on-device model)
EXPO_PUBLIC_API_URL=http://localhost:5000 npm run build:web   # same, but talks to the Flask API
```

All practices are pending agronomist review.
