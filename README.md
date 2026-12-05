# [nazwa robocza]

Hackathon, kategoria klasyczna, temat: „Nie marnuj — podaj dalej”.

Mobilna sieć społecznościowa i mały rynek dla młodych, niezależnych artystów. Prace zaliczeniowe z ASP, szkice, studia i training pieces nie muszą się marnować w szufladzie. Tutaj zyskują publiczność, trafiają na czyjś ekran albo ścianę i mogą zostać sprzedane.

## Założenia

**Problem.** Początkujący artyści mają trudność ze zbudowaniem pierwszej publiczności i z zarabianiem na swojej twórczości. Istniejące platformy (DeviantArt, Instagram, Behance) są głośne, nastawione na skończone „hity” i nie mają miejsca dla pracy w toku.

**Dla kogo:** studenci, amatorzy, artyści indie, doświadczeni artyści, odbiorcy i kolekcjonerzy.

**MVP:**
- rejestracja i logowanie nazwą użytkownika i hasłem,
- personalizacja profilu artysty (układ galerii, paleta, fonty, praca na okładce),
- typy prac: skończona, szkic, studium, zadanie (ASP), training piece, w toku,
- ustawianie pracy jako tapety i widżet ekranu głównego (Android),
- sprzedaż w stylu OLX: cena, status, kontakt przez czat, bez płatności w aplikacji,
- czat 1:1 z możliwością przypięcia pracy,
- hashtagi i filtry (typ, medium, cena, dostępność, orientacja, kolor),
- podgląd pracy na ścianie w AR (Google Scene Viewer).

**Po MVP:** płatny plan dla artystów (portfolio i sklep na własnej domenie, statystyki), wyszukiwanie w języku naturalnym (LLM → filtry), podpowiadanie tagów.

## Technologie

| Warstwa | Technologia |
|---|---|
| Aplikacja mobilna | Flutter (Android), Riverpod, go_router |
| Sieć | dio + retrofit; klient i modele generowane z OpenAPI przez swagger_parser + build_runner |
| Backend | Python 3.12, FastAPI, uv |
| Baza danych | SQLite (`backend/data/app.db`), SQLAlchemy 2.0, Alembic, Pydantic v2 |
| Autoryzacja | nazwa użytkownika + hasło (Argon2), token w nagłówku `Authorization: Bearer`, sesje w SQLite |
| Czat | REST + WebSocket do wypychania nowych wiadomości |
| Pliki | `backend/media/` serwowany przez FastAPI; miniatury i kolory przez Pillow |
| Natywnie | Kotlin: widżet ekranu głównego, tapeta |

## Uruchomienie

Wymagania: [uv](https://docs.astral.sh/uv/) (sam pobierze Pythona 3.12), Flutter SDK (stable), Android SDK.

### Backend

```bash
cd backend
cp .env.example .env              # Windows: copy .env.example .env
uv sync                           # tworzy .venv i instaluje zależności z uv.lock
uv run alembic upgrade head       # tworzy bazę SQLite w data/
uv run fastapi dev app/main.py --host 0.0.0.0
```

`--host 0.0.0.0` jest potrzebne, żeby telefon w tej samej sieci widział API. Uruchamiamy jeden proces (czat trzyma połączenia w pamięci).

- Swagger: http://localhost:8000/docs
- Testy: `uv run pytest`

### Aplikacja mobilna

```bash
cd mobile
cp .env.example .env              # Windows: copy .env.example .env
flutter pub get
dart run build_runner build       # generuje *.g.dart i *.freezed.dart
flutter run
```

Ustaw `API_BASE_URL` w `mobile/.env`. Domyślne `http://10.0.2.2:8000` działa na emulatorze Androida; na fizycznym telefonie użyj lokalnego adresu IP komputera (np. `http://192.168.1.20:8000`). `--dart-define=API_BASE_URL=...` nadpisuje `.env`. Backend musi nasłuchiwać na `0.0.0.0:8000`, a telefon i komputer muszą być w tej samej sieci. `./dev.sh linux` albo `./dev.sh android` robi to automatycznie.

### Klient API (po zmianie endpointów lub schematów)

```bash
cd backend && uv run python -m scripts.export_openapi   # zapisuje backend/openapi.json
cd ../mobile
dart run swagger_parser                                  # openapi.json → lib/core/api/generated/
dart run build_runner build
```

Nie edytuj ręcznie niczego w `lib/core/api/generated/`. Więcej w `mobile/README.md`.
