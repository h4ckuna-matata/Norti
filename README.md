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

Wymagania:

- [uv](https://docs.astral.sh/uv/) (sam pobierze Pythona 3.12),
- Flutter SDK (stable) z Android SDK (`adb` z platform-tools),
- tylko Linux, wersja desktopowa: `libsecret` (Fedora: `sudo dnf install libsecret-devel`, Ubuntu: `sudo apt install libsecret-1-dev`),
- dane demo: folder `backend/data/met_paintings` (obrazy, nie ma ich w gicie, weź od zespołu). Bez niego aplikacja działa, ale feed jest pusty.

### Szybki start: skrypt

Z głównego katalogu projektu:

```bash
./dev.sh                          # Windows (PowerShell): .\dev.ps1
```

Skrypt pyta, jak uruchomić aplikację (telefon przez Wi-Fi, telefon lub emulator przez adb, Linux desktop, sam backend) i na jakim urządzeniu. Resztę robi sam: migruje bazę, uruchamia backend (log w `/tmp/artapp-backend.log`, na Windowsie w `%TEMP%`), wgrywa dane demo, generuje kod Darta i uruchamia aplikację.

Lista urządzeń pokazuje:

- podłączone telefony i emulatory, z nazwą modelu,
- telefony z włączonym debugowaniem bezprzewodowym w tej samej sieci: wybierz, a skrypt sam się połączy,
- emulatory, które jeszcze nie działają: wybierz, a skrypt je uruchomi (tylko w trybie adb),
- **Pair a new wireless phone**: pierwsze połączenie z telefonem bez kabla. Na telefonie: *Ustawienia → Opcje programisty → Debugowanie bezprzewodowe → Sparuj urządzenie za pomocą kodu*, a potem wpisz w skrypcie adres z portem i kod z tego okna. Parowanie robi się raz na komputer.

Gdy jest tylko jedno urządzenie, skrypt wybiera je bez pytania.

Te same tryby można podać od razu, bez menu:

| Linux | Windows (PowerShell) | Co robi |
|---|---|---|
| `./dev.sh wifi [serial]` | `.\dev.ps1 wifi [serial]` | telefon w tej samej sieci co komputer (np. komputer na hotspocie z telefonu); API pod IP komputera |
| `./dev.sh android [serial]` | `.\dev.ps1 android [serial]` | telefon (USB albo bezprzewodowy adb) lub emulator; API przez tunel `adb reverse` |
| `./dev.sh linux` | – | aplikacja desktopowa na Linuksie |
| `./dev.sh backend` | `.\dev.ps1 backend` | tylko backend (migracje, start, dane demo) |

`serial` to identyfikator z `adb devices`; bez niego pojawia się lista urządzeń. Jeśli Windows blokuje skrypty: `powershell -ExecutionPolicy Bypass -File dev.ps1`.

`wifi`: adb (kabel albo bezprzewodowy) jest potrzebny tylko do instalacji, potem aplikacja łączy się z backendem przez Wi-Fi. Gdy komputer dostanie nowy adres IP (po ponownym połączeniu z siecią), uruchom skrypt jeszcze raz.

### Ręcznie

**1. Backend** (zostaw działający w osobnym terminalu):

```bash
cd backend
cp .env.example .env              # Windows: copy .env.example .env
uv sync                           # tworzy .venv i instaluje zależności z uv.lock
uv run alembic upgrade head       # tworzy/aktualizuje bazę SQLite w data/; po każdym git pull
uv run fastapi dev app/main.py --host 0.0.0.0
```

`--host 0.0.0.0` jest potrzebne, żeby telefon w tej samej sieci widział API. Uruchamiamy jeden proces (czat trzyma połączenia w pamięci).

- Swagger: http://localhost:8000/docs
- Testy: `uv run pytest`

**2. Dane demo** (raz, z głównego katalogu; nic nie robi, gdy baza ma już prace). Konta demo mają hasło `password123`.

```bash
uv run --project backend python scripts/faker.py --images-dir backend/data/met_paintings
```

**3. Aplikacja**:

```bash
cd mobile
cp .env.example .env              # Windows: copy .env.example .env
flutter pub get
dart run build_runner build       # generuje *.g.dart i *.freezed.dart (nie ma ich w gicie); po każdym git pull
```

Potem jedno z poniższych, zależnie od urządzenia:

```bash
# Linux desktop
flutter run -d linux --dart-define=API_BASE_URL=http://localhost:8000

# Emulator albo telefon (USB lub bezprzewodowy adb): tunel do backendu, potem run
adb devices                                       # serial urządzenia, np. emulator-5554
adb -s <serial> reverse tcp:8000 tcp:8000
flutter run -d <serial> --dart-define=API_BASE_URL=http://localhost:8000

# Telefon przez Wi-Fi (ta sama sieć, np. hotspot z telefonu); <ip> to adres komputera w tej sieci
#   Linux: ip -4 route get 1.1.1.1    Windows: ipconfig
flutter run -d <serial> --dart-define=API_BASE_URL=http://<ip>:8000
```

Adres API można też wpisać w `mobile/.env` (`API_BASE_URL`); `--dart-define` go nadpisuje. Hot restart (R) nie zmienia adresu, bo `--dart-define` ustawia się przy kompilacji: zatrzymaj aplikację (q) i uruchom ją ponownie.

### Emulator a czat na żywo: dlaczego `adb reverse`

Przez adres emulatora `10.0.2.2` zwykłe zapytania działają, ale czat na żywo (WebSocket) nie: sieć emulatora po cichu zrywa długie połączenia. `adb reverse tcp:8000 tcp:8000` robi tunel: gdy aplikacja łączy się z `localhost:8000` na urządzeniu, adb przekazuje to do portu 8000 na komputerze. Nic nie otwiera na zewnątrz i znika po restarcie urządzenia. Sprawdzenie: `adb -s <serial> reverse --list`, usunięcie: `adb -s <serial> reverse --remove tcp:8000`.

### Gdy coś nie działa

- **Build Androida pada na błędzie Kotlina we wtyczce** (np. `Unresolved reference 'SharePlusPendingIntent'`): stary cache po merge'u. `cd mobile && flutter clean`, potem uruchom jeszcze raz.
- **Błąd kompilacji Darta o brakujących `*.g.dart`/`*.freezed.dart`**: `cd mobile && dart run build_runner build`.
- **API nie odpowiada / brak tabel**: `cd backend && uv run alembic upgrade head`. Baza nie trzyma nic ważnego: można usunąć `backend/data/app.db` i zmigrować od nowa.
- **Telefon nie łączy się z backendem**: w `mobile/.env` nie może być `http://10.0.2.2:8000` (działa tylko w emulatorze), użyj `localhost` z `adb reverse` albo trybu `wifi`. Przy `wifi` telefon i komputer muszą być w tej samej sieci, a firewall musi przepuszczać port 8000 (Fedora: `sudo firewall-cmd --add-port=8000/tcp`, Windows: zezwól Pythonowi w sieciach prywatnych).
- **`adb: command not found`**: jest w `~/Android/Sdk/platform-tools/` (Windows: `%LOCALAPPDATA%\Android\Sdk\platform-tools\`). Skrypty znajdą go same.
- **`libsecret-1 not found` przy `flutter run -d linux`**: zainstaluj `libsecret` (patrz wymagania).

### Klient API (po zmianie endpointów lub schematów)

```bash
cd backend && uv run python -m scripts.export_openapi   # zapisuje backend/openapi.json
cd ../mobile
dart run swagger_parser                                  # openapi.json → lib/core/api/generated/
dart run build_runner build
```

Nie edytuj ręcznie niczego w `lib/core/api/generated/`. Więcej w `mobile/README.md`.
