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

## Rishi, the AI agent (`backend/agents/`)

Rishi is the one agent that talks to the farmer. It uses Claude (Opus 5.6) and calls tools; the tools are
plain code and return data, never answers:

| Tool | What it does |
|---|---|
| `search_practices` | Searches the granths with the trained model |
| `get_practice` | Full steps, safety notes and sources of one practice |
| `get_weather` | 4-day forecast for an Indian place (Open-Meteo, free) with fixed spray/irrigation rules |

Rishi answers only from tool results, names the granth, repeats safety notes, replies in the farmer's
language (Marathi, Hindi or English) and suggests the Kisan Call Centre when nothing fits.
`POST /api/rishi {"question", "lang", "profile": {"district", "crop"}}`. Without Anthropic credentials,
or if the API fails, it falls back to the search model's answer (`"mode": "basic"`), so the app keeps working.

Credentials on the server: `ant auth login`, or set `ANTHROPIC_API_KEY`
(ant CLI: https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart). Opus 5.6 needs the
Anthropic organisation's data retention set to 30 days.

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

## Put the backend online (Render)

`render.yaml` describes the service. In the Render dashboard: **New → Blueprint**, pick this repository,
enter `ANTHROPIC_API_KEY` when asked (or leave it empty: the search model still works), **Apply**.
The API is then at `https://krushi-ratan-api.onrender.com` (check `/api/health`).

- Only the GitHub Pages site may call it (`CORS_ORIGINS`).
- Rishi is limited to 20 questions per hour per farmer and 500 a day (`RISHI_PER_IP_PER_HOUR`,
  `RISHI_PER_DAY`); above that, answers come from the free search model.
- The free plan sleeps after 15 minutes idle and needs up to a minute to wake. The website wakes it when
  it opens and answers from its built-in model in the meantime.

Then build the website against it:
`EXPO_PUBLIC_API_URL=https://krushi-ratan-api.onrender.com npm run build:web`

## Run the website

```bash
cd web
npm install
npx expo start --web                       # development
npm run build:web                          # static site in web/dist (uses the on-device model)
EXPO_PUBLIC_API_URL=http://localhost:5000 npm run build:web   # same, but talks to the Flask API
```

All practices are pending agronomist review.
