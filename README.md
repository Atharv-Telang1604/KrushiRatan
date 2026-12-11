# Krushi Ratan (कृषी रत्न)

Voice-first farming companion — Flutter web app (frontend demo).

**Live demo:** https://atharv-telang1604.github.io/KrushiRatan/

Screens: language picker (मराठी / हिंदी / English), Home (weather, alerts, tasks),
Ask Rishi (voice/text advisor), Scan (crop disease check), Remedies (Sangam
knowledge base), Market (mandi prices with selling advice).

> Demo build: advisor answers, scan results and prices are sample data.

## Run locally

```bash
flutter pub get
flutter run -d chrome
```

## Build

```bash
flutter build web --release --no-web-resources-cdn
```

## Layout

- `lib/main.dart` – app shell, navigation, language switcher
- `lib/screens/` – one file per tab
- `lib/data.dart` – sample data (to be replaced by FastAPI backend calls)
- `lib/l10n.dart` – UI text in English, Marathi, Hindi
- `firebase.json`, `.firebaserc` – Firebase Hosting config (project `krushiratan`)
