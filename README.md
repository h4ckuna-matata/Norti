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

Adres API ustawiasz w `mobile/.env` (`API_BASE_URL`); `--dart-define=API_BASE_URL=...` nadpisuje `.env`. Domyślnie (i w `.env.example`) aplikacja łączy się z `http://localhost:8000`: działa na Linuksie, a na Androidzie (emulator albo telefon na kablu USB) po `adb reverse`, opisanym niżej. Jeśli masz starszy `.env` z `http://10.0.2.2:8000`, zmień go na `localhost` (czat na żywo przez `10.0.2.2` nie działa, patrz niżej). Na fizycznym telefonie bez kabla użyj lokalnego IP komputera; backend musi nasłuchiwać na `0.0.0.0:8000`. `./dev.sh linux` albo `./dev.sh android [serial]` robi to wszystko sam.

Telefon bez kabla, w tej samej sieci co komputer (np. komputer na hotspocie z telefonu): `./dev.sh wifi`. Telefon musi być podłączony przez USB tylko do instalacji; aplikacja dostaje adres IP komputera w tej sieci i potem można odłączyć kabel. Gdy komputer dostanie nowy adres (po ponownym połączeniu z siecią), uruchom `./dev.sh wifi` jeszcze raz.

### Emulator Androida a czat na żywo (`adb reverse`)

**Problem.** Przez `10.0.2.2` zwykłe zapytania działają, ale czat na żywo (WebSocket) nie: sieć emulatora po cichu zrywa długie połączenia. Nowe wiadomości widać wtedy dopiero po wyjściu i wejściu do czatu.

**Rozwiązanie: `adb reverse`.** `adb` to oficjalne narzędzie z Android SDK, to samo, którego Flutter używa do instalowania aplikacji na emulatorze. `adb reverse tcp:8000 tcp:8000` robi tunel: gdy aplikacja w emulatorze łączy się z `localhost:8000`, adb przekazuje to połączenie do portu 8000 na Twoim komputerze, czyli do backendu. Nic nie otwiera na zewnątrz, działa tylko między Twoim komputerem a emulatorem i znika po restarcie emulatora.

Krok po kroku (backend już działa na porcie 8000):

```bash
adb devices                              # lista emulatorów, np. emulator-5554
adb -s emulator-5554 reverse tcp:8000 tcp:8000   # tunel; powtórz dla każdego emulatora
adb -s emulator-5554 reverse --list      # sprawdzenie: powinno pokazać tcp:8000 tcp:8000
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://localhost:8000
```

Jeśli `adb` nie jest w PATH, jest w `~/Android/Sdk/platform-tools/adb`. Hot restart (R) nie zmienia adresu API, bo `--dart-define` ustawia się przy kompilacji: trzeba zatrzymać aplikację (q) i uruchomić ją ponownie z tą komendą.

Usunięcie tunelu: `adb -s emulator-5554 reverse --remove tcp:8000`. Po restarcie emulatora tunel trzeba ustawić od nowa.

`./dev.sh android [serial]` robi to wszystko sam dla jednego urządzenia (emulatora albo telefonu); gdy nic nie jest podłączone, uruchamia emulator, a gdy podłączonych jest kilka, trzeba podać `serial`. Telefon bez kabla: `./dev.sh wifi`, jak wyżej.

### Klient API (po zmianie endpointów lub schematów)

```bash
cd backend && uv run python -m scripts.export_openapi   # zapisuje backend/openapi.json
cd ../mobile
dart run swagger_parser                                  # openapi.json → lib/core/api/generated/
dart run build_runner build
```

Nie edytuj ręcznie niczego w `lib/core/api/generated/`. Więcej w `mobile/README.md`.
