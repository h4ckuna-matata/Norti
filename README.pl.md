[English](README.md) | **Polski**

# Norti

**Drugie życie dla prac młodych artystów.**

[![Obejrzyj demo aplikacji](https://img.shields.io/badge/▶_Obejrzyj_demo-E63946?style=for-the-badge)](https://drive.google.com/drive/folders/1n1xLZdOhyKajOmA6ODmkJrvGwY6b5ufR?usp=drive_link)

🏆 **3. miejsce** na hackathonie **BIT Festival 2026**, kategoria klasyczna, temat: „Nie marnuj, podaj dalej”.

**Autorzy:**

- Stanisław Dera – [@stanislawdera](https://github.com/stanislawdera)
- Marcin Skrzypek – [@mew6210](https://github.com/mew6210)
- Karol Szypuła – [@Tfoedy](https://github.com/Tfoedy)

## O aplikacji

Aplikacja mobilna (również desktopowa), która daje drugie życie pracom młodych artystów. 
Prace zaliczeniowe z ASP, szkice, studia i obrazy z pracowni zwykle kończą w szufladzie albo na strychu. U nas trafiają do odbiorców z okolicy, na ich ekran, na ich ścianę, a jeśli autor chce, także do sprzedaży.

## Marnotractwo i drugie życie

Student sztuki w ciągu kilku lat studiów maluje dziesiątki prac. Większość z nich nigdy nie wychodzi poza pracownię: nie ma gdzie ich pokazać, nie ma komu ich sprzedać, a po kilku latach zajmują miejsce i lądują w koszu.

Istniejące kanały słabo to rozwiązują:

- Instagram i Behance premiują dopracowane „hity” i regularne publikowanie. Początkujący autor ginie w algorytmie, a jego odbiorcy są rozsiani po świecie, więc trudno o sprzedaż obrazu, który trzeba fizycznie przekazać.
- OLX i podobne serwisy sprzedażowe nie są miejscem dla sztuki: brak w nich kontekstu autora, jego stylu i drogi.
- Galerie są poza zasięgiem studenta pierwszego czy drugiego roku.
- Platformy takie jak DeviantArt nie są nastawione pod sztukę rzeczywistą, fizyczną, lecz na cyfrową, i mają takie same bolączki jak powyżej.

Po drugiej stronie są ludzie, którzy chętnie powiesiliby w domu oryginał zamiast plakatu z sieciówki lub co gorsza AI-slopu, ale nie wiedzą, gdzie szukać, i nie potrafią sobie wyobrazić, jak obraz będzie wyglądał u nich na ścianie.

## Rozwiązanie

Norti łączy te dwie strony. Artysta fotografuje pracę telefonem, aplikacja sama ją prostuje (model neural network!) i publikuje. Odbiorca przegląda prace najpierw z własnego miasta, sprawdza, jak obraz wygląda na jego ścianie w prawdziwym rozmiarze, i pisze do autora. Prace, które nie są na sprzedaż, też znajdują odbiorców: jako tapeta, widżet na ekranie głównym albo po prostu polubienie, które trafia do artysty jako wiadomość.

Kluczowe założenia:

- **Lokalnie przede wszystkim.** Feed zaczyna od prac z wybranego miasta i oddala się stopniowo. Obraz łatwiej przekazać osobie z tego samego miasta, a lokalna publiczność to dla początkującego autora najbardziej realna pierwsza publiczność.
- **Kontakt zamiast koszyka.** Sprzedaż działa jak w ogłoszeniach: cena, status i rozmowa z autorem. Bez płatności w aplikacji, bez prowizji, bez barier na start.
- **Artysta jest w centrum.** Feed jest ułożony według autorów, nie pojedynczych postów, a profil można dopasować do własnego stylu jak portfolio. UI jest poddane obrazom, nie przeszkadza.

## Funkcjonalności

### Feed

- Pionowe przewijanie między artystami, poziome między pracami jednego artysty. Odbiorca poznaje autora, a nie tylko pojedynczy obraz.
- Kolejność zależy od odległości: najpierw artyści z wybranego miasta, potem z coraz dalszych (odległość liczona z współrzędnych miast). Miasto zmienia się w menu: własne miasto z profilu, dowolne inne albo cała Polska.
- Co trzecie miejsce w feedzie dostaje obserwowany artysta, ale tylko jeśli dodał coś w ostatnich 14 dniach. Dzięki temu obserwowani nie zasłaniają nowych, lokalnych autorów.
- Tło pod pracą przyjmuje stonowany, dominujący kolor obrazu.
- Powiększanie gestem, panel ze szczegółami: autor, miasto, wymiary w cm, cena i status, hashtagi, opis.
- Przy słabym łączu przewijanie pozostaje płynne: sąsiednie prace są wczytywane z wyprzedzeniem, a dalsze pobierane na dysk bez obciążania pamięci. Zanim obraz się wczyta, widać jego rozmyty podgląd (BlurHash).

### Dodawanie pracy

- Ekran z krótką instrukcją, jak sfotografować pracę (światło dzienne, ciemne tło, telefon równolegle do pracy).
- Automatyczne wykrywanie krawędzi obrazu na zdjęciu (OpenCV, działa na telefonie, bez wysyłania zdjęcia na serwer). Wykrywanie łączy kilka metod, żeby radzić sobie np. z czerwonym obrazem na szarej podłodze albo jasnym papierem na jasnej ścianie.
- Ręczna korekta narożników przeciąganiem, potem prostowanie perspektywy. Wynik wygląda jak skan, nie jak zdjęcie zrobione pod kątem.
- Jedno pole opisu: pierwsza linia to tytuł, hashtagi wpisuje się wprost w tekst (`#akwarela #studium`).
- Wymiary w centymetrach; wysokość podpowiada się sama z proporcji zeskanowanego obrazu.
- Tryb „na sprzedaż” z ceną (puste pole oznacza cenę do negocjacji) albo „tylko pokazuję”. Wybór miasta.
- Formularz nie przepada przy błędzie sieci.

### Obraz na ścianie - funkcje rozszerzonej rzeczywistości

- **AR (ARCore):** aplikacja wykrywa ścianę i wiesza na niej obraz w jego prawdziwym rozmiarze, na podstawie wymiarów podanych przez autora. Obraz można przesuwać po ścianie, a widok udostępnić jako zdjęcie.
- **Bez AR:** na telefonach bez obsługi ARCore użytkownik robi zdjęcie swojej ściany i umieszcza na nim obraz: przesuwanie, skalowanie i obrót dwoma palcami, wybór ramy (czarna, biała, dąb, orzech, złota, metal, z passe-partout) i udostępnianie gotowej wizualizacji.
Dzięki temu, nawet na podstwowych urządzeniach funkcja ta działa bardzo dobrze.

### Tapeta i widżet

- Ustawienie dowolnej pracy jako tapety jednym przyciskiem.
- Automatyczna zmiana tapety na losową pracę z feedu co wybrany czas (od 15 minut do 30 dni).
- Widżet ekranu głównego z rotującą pracą, tytułem i autorem. Dotknięcie otwiera pracę w aplikacji.

Prace, które nie są na sprzedaż, też są w ten sposób oglądane na co dzień, a autor zyskuje odbiorców.

### Kontakt i sprzedaż

- Czat 1:1 w czasie rzeczywistym (WebSocket), z listą rozmów, datami i ponawianiem niewysłanej wiadomości.
- Do wiadomości można przypiąć pracę, o którą chodzi.
- „Zaproponuj zakup” wysyła autorowi zapytanie z ceną jako wiadomość w czacie. Jedno zapytanie na pracę.
- Autor oznacza pracę jako zarezerwowaną lub sprzedaną prosto z rozmowy. Status widać w feedzie i na profilu.
- Polubienie pracy trafia do autora jako wiadomość („podoba mi się ta praca”), więc jest początkiem rozmowy, a nie tylko licznikiem.

### Profil artysty

Profil działa jak osobiste portfolio, które artysta układa sam, z podglądem zmian na żywo:

- awatar i baner (z galerii telefonu albo z jednej z własnych prac),
- nazwa, nagłówek, uczelnia lub pracownia, miasto, do 3 linków (portfolio, Instagram, sklep),
- oznaczenie „przyjmuję zlecenia” (pulsujący znaczek przy zdjęciu),
- do 6 wyróżnionych prac na górze profilu,
- cztery układy galerii (siatka, mozaika, katalog, pasek) z wyborem liczby kolumn i odstępów,
- kształty awatara i prac, krój pisma, kolory tła, tekstu i akcentu, faktura tła, 12 gotowych motywów i przycisk „losowy wygląd”,
- ostrzeżenie o zbyt niskim kontraście tekstu z przyciskiem automatycznej poprawy,
- kolejność sekcji (o mnie, wyróżnione, galeria, na sprzedaż, linki) i ich ukrywanie przeciąganiem.

Odbiorca widzi na profilu liczbę prac, prac na sprzedaż i obserwujących, może obserwować autora i napisać do niego.

### Wyszukiwanie

- Wyszukiwanie osób po nazwie lub `@nazwie_użytkownika`.
- API obsługuje też filtrowanie prac po hashtagu, mieście i statusie.

### Dostępność (accessibility)
- Język polski i angielski.
- Motyw jasny, ciemny lub systemowy.
- Regulowana wielkość tekstu z podglądem.
- Odwrócenie kolorów interfejsu, przy którym prace zachowują prawdziwe kolory.
- „Zwykłe profile”: wszystkie profile w jednolitym stylu aplikacji, dla osób, którym własne kolory i kroje artystów utrudniają czytanie.

### Konto i prywatność

- Rejestracja i logowanie nazwą użytkownika i hasłem.
- Serwer usuwa ze zdjęć metadane EXIF, w tym lokalizację GPS, i konwertuje kolory do sRGB, żeby zdjęcia z telefonów (Display P3) nie traciły nasycenia.

## Technologie

| Warstwa | Technologia |
|---|---|
| Aplikacja mobilna | Flutter (Android), Riverpod, go_router |
| Przetwarzanie zdjęć na telefonie | OpenCV (opencv_dart), w osobnym wątku |
| Natywnie (Kotlin) | AR: ARCore + OpenGL ES; tapeta i widżet: WorkManager |
| Sieć | dio + retrofit; klient i modele generowane z OpenAPI |
| Backend | Python 3.12, FastAPI, uv |
| Baza danych | SQLite, SQLAlchemy 2.0, Alembic, Pydantic v2 |
| Czat | REST + WebSocket |
| Obrazy | Pillow: miniatury, konwersja kolorów, usuwanie metadanych, BlurHash |
| Wdrożenie | Docker na mikr.us, obraz budowany przez GitHub Actions (GHCR) |

Testy: `pytest` dla backendu (autoryzacja, prace, czat, feed, hashtagi, profile, obróbka obrazów) i `flutter test` dla aplikacji (logika feedu, wykrywanie narożników, upload, czat, dostępność, porównania zrzutów ekranu).

## Rozwój w przyszłości - co dalej

- Typy prac (skończona, szkic, studium, praca zaliczeniowa, w toku) i filtry: medium, cena, orientacja, kolor.
- Wyszukiwanie w języku naturalnym („coś niebieskiego do salonu do 500 zł”) zamieniane przez model językowy na filtry.
- Podpowiadanie hashtagów na podstawie obrazu.
- Plan płatny dla artystów: portfolio i sklep na własnej domenie, statystyki odwiedzin.
- Wersja na iOS, webowa, desktopowa - jest to proste z uwagi na zastosowanie Fluttera.

## Przetestowanie aplikacji
Backend jest hostowany na naszym VPSie, zatem aby przetestować aplikację, wystarczy zainstalować plik APK z sekcji Release na GitHubie i wszystko będzie działać.

### Backend
Można hostować samemu.
Wymagania:

- [uv](https://docs.astral.sh/uv/) (sam pobierze Pythona 3.12),
- Flutter SDK (stable) z Android SDK (`adb` z platform-tools),
- tylko Linux, wersja desktopowa: `libsecret` (Fedora: `sudo dnf install libsecret-devel`, Ubuntu: `sudo apt install libsecret-1-dev`),
- dane demo: folder `backend/data/met_paintings` (obrazy, nie ma ich w gicie). Bez niego aplikacja działa, ale feed jest pusty.

Konta demo mają hasło `password123`.

### Szybki start: skrypt

Z głównego katalogu projektu:

```bash
./dev.sh

```

Skrypt pyta, jak uruchomić aplikację (telefon przez Wi-Fi, telefon lub emulator przez adb, Linux desktop, sam backend) i na jakim urządzeniu. Resztę robi sam: migruje bazę, uruchamia backend (log w `/tmp/artapp-backend.log`, na Windowsie w `%TEMP%`), wgrywa dane demo, generuje kod Darta i uruchamia aplikację.

Lista urządzeń pokazuje podłączone telefony i emulatory, telefony z debugowaniem bezprzewodowym w tej samej sieci, niedziałające jeszcze emulatory (skrypt je uruchomi) oraz opcję **Pair a new wireless phone** do pierwszego połączenia bez kabla (na telefonie: *Ustawienia → Opcje programisty → Debugowanie bezprzewodowe → Sparuj urządzenie za pomocą kodu*).

Tryby można podać od razu, bez menu:

| Linux | Windows (PowerShell) | Co robi |
|---|---|---|
| `./dev.sh wifi [serial]` | `.\dev.ps1 wifi [serial]` | telefon w tej samej sieci co komputer; API pod IP komputera |
| `./dev.sh android [serial]` | `.\dev.ps1 android [serial]` | telefon lub emulator; API przez tunel `adb reverse` |
| `./dev.sh linux` | – | aplikacja desktopowa na Linuksie |
| `./dev.sh backend` | `.\dev.ps1 backend` | tylko backend (migracje, start, dane demo) |

`serial` to identyfikator z `adb devices`. Jeśli Windows blokuje skrypty: `powershell -ExecutionPolicy Bypass -File dev.ps1`.

### Ręcznie

**1. Backend** (w osobnym terminalu):

```bash
cd backend
cp .env.example .env              # Windows: copy .env.example .env
uv sync
uv run alembic upgrade head       # po każdym git pull
uv run fastapi dev app/main.py --host 0.0.0.0
```

Uruchamiamy jeden proces (czat trzyma połączenia w pamięci). Swagger: http://localhost:8000/docs, testy: `uv run pytest`.

**2. Dane demo** (raz, z głównego katalogu; nic nie robi, gdy baza ma już prace):

```bash
uv run --project backend python scripts/faker.py --images-dir backend/data/met_paintings
```

**3. Aplikacja**:

```bash
cd mobile
cp .env.example .env              # Windows: copy .env.example .env
flutter pub get
dart run build_runner build       # po każdym git pull
```

Potem jedno z poniższych:

```bash
# Linux desktop
flutter run -d linux --dart-define=API_BASE_URL=http://localhost:8000

# Emulator albo telefon przez adb: tunel do backendu, potem run
adb -s <serial> reverse tcp:8000 tcp:8000
flutter run -d <serial> --dart-define=API_BASE_URL=http://localhost:8000

# Telefon przez Wi-Fi (ta sama sieć); <ip> to adres komputera
flutter run -d <serial> --dart-define=API_BASE_URL=http://<ip>:8000
```

Adres API można też wpisać w `mobile/.env` (`API_BASE_URL`); `--dart-define` go nadpisuje i ustawia się przy kompilacji, więc po zmianie trzeba uruchomić aplikację od nowa (hot restart nie wystarczy).

W emulatorze używamy `adb reverse` zamiast adresu `10.0.2.2`, bo sieć emulatora po cichu zrywa długie połączenia WebSocket, czyli czat na żywo.

Wdrożenie backendu na serwer: `backend/DEPLOYING.md`.

### Klient API (po zmianie endpointów)

```bash
cd backend && uv run python -m scripts.export_openapi   # zapisuje backend/openapi.json
cd ../mobile
dart run swagger_parser                                  # generuje lib/core/api/generated/
dart run build_runner build
```
