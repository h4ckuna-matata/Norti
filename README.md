[nazwa robocza]

Hackathon, kategoria klasyczna, temat: „Nie marnuj — podaj dalej”

Mobilna sieć społecznościowa i mały rynek dla młodych, niezależnych artystów. Prace zaliczeniowe z ASP, szkice, studia i training pieces nie muszą się marnować w szufladzie. Tutaj zyskują publiczność, trafiają na czyjś ekran albo ścianę i mogą zostać sprzedane.

Problem

Początkujący artyści mają trudność ze zbudowaniem pierwszej publiczności i z zarabianiem na swojej twórczości. Istniejące platformy (DeviantArt, Instagram, Behance) są głośne, nastawione na skończone „hity” i nie mają miejsca dla pracy w toku.

Dla kogo
Studenci, amatorzy, artyści indie
Doświadczeni artyści
Odbiorcy i kolekcjonerzy takiej sztuki
Funkcje MVP
Logowanie e-mailem i hasłem
Rozbudowana personalizacja profilu artysty: układ galerii, paleta, fonty, praca na okładce
Typy prac: skończona, szkic, studium, zadanie (ASP), training piece, w toku
Ustawianie pracy jako tapety (Android)
Widżet ekranu głównego z pracami
Kupno w stylu klasycznego OLX: cena, status, kontakt przez czat, bez płatności w aplikacji
Czat 1:1 z możliwością przypięcia konkretnej pracy
Hashtagi i filtrowanie (typ pracy, medium, cena, dostępność, orientacja, kolor)
Podgląd pracy na ścianie w AR, w rzeczywistej skali (Google Scene Viewer)
Monetyzacja (po MVP)

Plan płatny dla artystów: portfolio i sklep jako strona www na własnej domenie, generowane z profilu, oraz zaawansowane statystyki.

Później planujemy też wyszukiwanie w języku naturalnym (LLM zamienia zapytanie na filtry) i podpowiadanie tagów przy dodawaniu pracy.

Technologia
Warstwa	Technologia
Aplikacja mobilna	Flutter (Android)
Stan / nawigacja	Riverpod, go_router
Sieć	dio + retrofit; klient API i modele generowane z OpenAPI FastAPI przez swagger_parser (retrofit + freezed), potem build_runner; ciasteczko sesji obsługuje dio_cookie_manager + cookie_jar (trwały słoik na dysku)
Backend	Python 3.12, FastAPI, Uvicorn
Baza danych	SQLite (plik backend/data/app.db), SQLAlchemy 2.0 + Alembic (migracje), Pydantic v2
Autoryzacja	e-mail + hasło (Argon2), sesja po stronie serwera: losowy identyfikator w ciasteczku HttpOnly, sesje w tabeli sessions w SQLite
Czat	wysyłanie i historia przez REST; nowe wiadomości wypychane na żywo przez WebSocket (FastAPI ↔ web_socket_channel)
Pliki	lokalny folder backend/media/ serwowany przez FastAPI (StaticFiles); miniatury i dominujące kolory przez Pillow
Natywnie	Kotlin: widżet ekranu głównego, tapeta
Uruchomienie
Backend
bash
cd backend
cp .env.example .env              # m.in. BASE_URL, czas życia sesji
uv venv                           # bierze Pythona 3.12 z .python-version (uv sam go pobierze)
source .venv/bin/activate         # Windows (PowerShell): .venv\Scripts\activate
uv pip install -r requirements.txt
alembic upgrade head              # tworzy bazę SQLite w data/
pytest                            # testy backendu
uvicorn app.main:app --reload --host 0.0.0.0   # 0.0.0.0, żeby telefon w tej samej sieci widział API
                                                # jeden proces, bez --workers (czat trzyma połączenia w pamięci)
odnośnie AR to się potem dostosuje

Dokumentacja API (Swagger): http://localhost:8000/docs

Klient API (po każdej zmianie endpointów lub schematów)
bash
cd backend && python -m scripts.export_openapi   # zapisuje backend/openapi.json (commitujemy)
cd ../mobile
dart run swagger_parser                          # openapi.json → lib/core/api/generated/
dart run build_runner build --delete-conflicting-outputs

Nie edytuj ręcznie niczego w lib/core/api/generated/.

Aplikacja mobilna
bash
cd mobile
flutter pub get
cp .env.example .env              # API_BASE_URL, np. http://10.0.2.2:8000 dla emulatora
dart run build_runner build --delete-conflicting-outputs
flutter run

Ekran startowy to tylko zaślepka: pokazuje wynik GET /health, czyli czy aplikacja widzi backend.

Windows: te same komendy w PowerShell, tylko `copy` zamiast `cp` i aktywacja venv jak wyżej. Repo wymusza końce linii LF (.gitattributes).

Wymagania: uv (instaluje Pythona 3.12; Linux: `curl -LsSf https://astral.sh/uv/install.sh | sh`, Windows: `powershell -c "irm https://astral.sh/uv/install.ps1 | iex"`), Flutter SDK (stable), Android SDK. Do AR potrzebny jest fizyczny telefon z obsługą ARCore (Google Play Services for AR).

Struktura
backend/
  app/
    main.py       inicjalizacja FastAPI, routery
    core/         konfiguracja, bezpieczeństwo (hasła, sesje), połączenie z bazą
    models/       modele SQLAlchemy
    schemas/      schematy Pydantic (request/response)
    api/          endpointy: auth, users, artworks, search, chat, events
    services/     logika: zapis plików, obróbka obrazów, generowanie modeli AR (.glb)
  alembic/        migracje
  scripts/        export_openapi.py
  openapi.json    wyeksportowana specyfikacja API (w repo, źródło dla klienta mobilnego)
  data/           plik bazy SQLite (poza repo, w .gitignore)
  media/          wgrane obrazy, miniatury i modele .glb (poza repo, w .gitignore)
  tests/
mobile/
  lib/
    app/          router, motyw
    core/         dio (interceptory), design system
    core/api/generated/  klient retrofit i modele wygenerowane z openapi.json
    features/*/data/     repozytoria opakowujące wygenerowany klient
    features/     auth, feed, artwork, profile, search, chat, widget
  android/        natywny widżet ekranu głównego
  swagger_parser.yaml   konfiguracja generatora klienta
Czat
GET /conversations zwraca listę rozmów.
GET /conversations/{id}/messages?before=... zwraca historię ze stronicowaniem.
POST /conversations/{id}/messages wysyła wiadomość (opcjonalnie z artwork_id przypiętej pracy).
WS /ws (uwierzytelniany tym samym ciasteczkiem sesji) służy tylko do odbioru: serwer wypycha nowe wiadomości do odbiorcy, jeśli ten jest online.

Po zerwaniu połączenia aplikacja łączy się ponownie z rosnącym odstępem i dociąga brakujące wiadomości przez REST.

Szczegóły architektury, zasady projektowe i konwencje znajdziesz w CLAUDE.md.
