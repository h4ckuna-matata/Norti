**English** | [Polski](README.pl.md)

# Norti

**A second life for the work of young artists.**

[![Watch the demo](https://img.shields.io/badge/▶_Watch_the_demo-E63946?style=for-the-badge)](https://drive.google.com/drive/folders/1n1xLZdOhyKajOmA6ODmkJrvGwY6b5ufR?usp=drive_link)

🏆 **3rd place** at the **BIT Festival 2026** hackathon, classic category, theme: "Nie marnuj, podaj dalej" ("Don't waste it, pass it on").

**Authors:**

- Stanisław Dera – [@stanislawdera](https://github.com/stanislawdera)
- Marcin Skrzypek – [@mew6210](https://github.com/mew6210)
- Karol Szypuła – [@Tfoedy](https://github.com/Tfoedy)

## About the app

A mobile (and desktop) app that gives the work of young artists a second life.
Art school coursework, sketches, studies and studio paintings usually end up in a drawer or in the attic. With Norti they reach people nearby: on their screens, on their walls and, if the artist wishes, up for sale.

## Waste and a second life

An art student paints dozens of pieces over a few years of study. Most of them never leave the studio: there is nowhere to show them and no one to sell them to, and after a few years they take up space and end up in the bin.

Existing channels don't solve this well:

- Instagram and Behance reward polished "hits" and regular posting. A beginner gets lost in the algorithm, and their audience is scattered around the world, which makes it hard to sell a painting that has to be handed over physically.
- OLX and similar classifieds sites are no place for art: they lack the context of the artist, their style and their journey.
- Galleries are out of reach for a first- or second-year student.
- Platforms such as DeviantArt focus on digital rather than real, physical art, and share the problems listed above.

On the other side are people who would gladly hang an original at home instead of a chain-store poster or, worse, AI slop, but don't know where to look and can't picture how a painting would look on their wall.

## The solution

Norti connects the two sides. The artist photographs a piece with their phone, and the app straightens it automatically (with a neural network model!) and publishes it. The viewer browses work from their own city first, checks how a painting looks on their wall at its real size, and messages the artist. Pieces that are not for sale find an audience too: as a wallpaper, a home screen widget, or simply a like that reaches the artist as a message.

Key principles:

- **Local first.** The feed starts with work from the selected city and gradually moves further out. A painting is easier to hand over to someone in the same city, and for a beginner a local audience is the most realistic first audience.
- **Contact instead of a cart.** Selling works like classified ads: a price, a status and a conversation with the artist. No in-app payments, no commission, no barriers to getting started.
- **The artist is at the centre.** The feed is organised by artist, not by individual post, and a profile can be styled like a portfolio. The UI gives way to the art and stays out of its way.

## Features

### Feed

- Scroll vertically between artists and horizontally between one artist's pieces. Viewers get to know the artist, not just a single painting.
- Order depends on distance: artists from the selected city first, then from further and further away (distance is calculated from city coordinates). The city can be changed in the menu: your profile city, any other city, or all of Poland.
- Every third slot in the feed goes to a followed artist, but only if they have posted something in the last 14 days. This way followed artists don't crowd out new, local ones.
- The background behind a piece takes on a muted version of its dominant colour.
- Pinch to zoom, and a details panel: artist, city, dimensions in cm, price and status, hashtags, description.
- Scrolling stays smooth on a weak connection: neighbouring pieces are preloaded, and further ones are downloaded to disk without using up memory. Until an image loads, a blurred preview is shown (BlurHash).

### Adding a piece

- A screen with short instructions on how to photograph a piece (daylight, dark background, phone parallel to the piece).
- Automatic detection of the painting's edges in the photo (OpenCV, runs on the phone, without sending the photo to a server). Detection combines several methods to handle cases such as a red painting on a grey floor or light paper on a light wall.
- Manual corner adjustment by dragging, followed by perspective correction. The result looks like a scan, not a photo taken at an angle.
- A single description field: the first line is the title, and hashtags are typed directly in the text (`#akwarela #studium`).
- Dimensions in centimetres; the height is suggested automatically from the proportions of the scanned image.
- "For sale" mode with a price (an empty field means the price is negotiable) or "just showing". City selection.
- The form is not lost on a network error.

### Art on your wall - augmented reality features

- **AR (ARCore):** the app detects a wall and hangs the painting on it at its real size, based on the dimensions given by the artist. The painting can be moved along the wall, and the view can be shared as a photo.
- **Without AR:** on phones without ARCore support, the user takes a photo of their wall and places the painting on it: moving, scaling and rotating with two fingers, choosing a frame (black, white, oak, walnut, gold, metal, with a mat) and sharing the finished visualisation.
As a result, this feature works very well even on basic devices.

### Wallpaper and widget

- Set any piece as your wallpaper with one button.
- Automatically change the wallpaper to a random piece from the feed at a chosen interval (from 15 minutes to 30 days).
- A home screen widget with a rotating piece, its title and artist. Tapping it opens the piece in the app.

This way, pieces that are not for sale are also seen every day, and the artist gains an audience.

### Contact and sales

- Real-time 1:1 chat (WebSocket), with a conversation list, dates and retry for unsent messages.
- The piece in question can be attached to a message.
- "Offer to buy" sends the artist an enquiry with a price as a chat message. One enquiry per piece.
- The artist marks a piece as reserved or sold directly from the conversation. The status is visible in the feed and on the profile.
- Liking a piece reaches the artist as a message ("I like this piece"), so it starts a conversation rather than just adding to a counter.

### Artist profile

The profile works as a personal portfolio that the artist arranges themselves, with a live preview of changes:

- avatar and banner (from the phone gallery or one of their own pieces),
- name, headline, school or studio, city, up to 3 links (portfolio, Instagram, shop),
- an "open for commissions" marker (a pulsing badge next to the photo),
- up to 6 featured pieces at the top of the profile,
- four gallery layouts (grid, mosaic, catalogue, strip) with a choice of column count and spacing,
- avatar and artwork shapes, typeface, background, text and accent colours, background texture, 12 ready-made themes and a "random look" button,
- a warning when text contrast is too low, with an automatic fix button,
- reordering sections (about me, featured, gallery, for sale, links) by dragging, and hiding them.

On the profile, viewers see the number of pieces, pieces for sale and followers, and can follow the artist and message them.

### Search

- Search for people by name or `@username`.
- The API also supports filtering pieces by hashtag, city and status.

### Accessibility

- Polish and English.
- Light, dark or system theme.
- Adjustable text size with a preview.
- Inverted interface colours, with artwork keeping its true colours.
- "Plain profiles": all profiles in the app's uniform style, for people who find artists' custom colours and typefaces hard to read.

### Account and privacy

- Sign up and log in with a username and password.
- The server strips EXIF metadata from photos, including GPS location, and converts colours to sRGB so that phone photos (Display P3) don't lose saturation.

## Technologies

| Layer | Technology |
|---|---|
| Mobile app | Flutter (Android), Riverpod, go_router |
| On-device photo processing | OpenCV (opencv_dart), in a separate thread |
| Native (Kotlin) | AR: ARCore + OpenGL ES; wallpaper and widget: WorkManager |
| Networking | dio + retrofit; client and models generated from OpenAPI |
| Backend | Python 3.12, FastAPI, uv |
| Database | SQLite, SQLAlchemy 2.0, Alembic, Pydantic v2 |
| Chat | REST + WebSocket |
| Images | Pillow: thumbnails, colour conversion, metadata removal, BlurHash |
| Deployment | Docker on mikr.us, image built by GitHub Actions (GHCR) |

Tests: `pytest` for the backend (authorisation, artworks, chat, feed, hashtags, profiles, image processing) and `flutter test` for the app (feed logic, corner detection, upload, chat, accessibility, screenshot comparisons).

## Future development - what's next

- Artwork types (finished, sketch, study, coursework, in progress) and filters: medium, price, orientation, colour.
- Natural language search ("something blue for the living room under 500 PLN") turned into filters by a language model.
- Hashtag suggestions based on the image.
- A paid plan for artists: a portfolio and shop on their own domain, visit statistics.
- iOS, web and desktop versions, which is straightforward thanks to Flutter.

## Trying out the app

The backend is hosted on our VPS, so to try the app just install the APK from the Releases section on GitHub and everything will work.

### Backend

You can also host it yourself.
Requirements:

- [uv](https://docs.astral.sh/uv/) (downloads Python 3.12 by itself),
- Flutter SDK (stable) with the Android SDK (`adb` from platform-tools),
- Linux only, desktop version: `libsecret` (Fedora: `sudo dnf install libsecret-devel`, Ubuntu: `sudo apt install libsecret-1-dev`),
- demo data: the `backend/data/met_paintings` folder (images, not in git). The app works without it, but the feed is empty.

Demo accounts use the password `password123`.

### Quick start: script

From the project root:

```bash
./dev.sh

```

The script asks how to run the app (phone over Wi-Fi, phone or emulator over adb, Linux desktop, backend only) and on which device. It does the rest itself: migrates the database, starts the backend (log in `/tmp/artapp-backend.log`, on Windows in `%TEMP%`), loads the demo data, generates the Dart code and runs the app.

The device list shows connected phones and emulators, phones with wireless debugging on the same network, emulators that aren't running yet (the script will start them) and a **Pair a new wireless phone** option for connecting for the first time without a cable (on the phone: *Settings → Developer options → Wireless debugging → Pair device with pairing code*).

Modes can be given directly, skipping the menu:

| Linux | Windows (PowerShell) | What it does |
|---|---|---|
| `./dev.sh wifi [serial]` | `.\dev.ps1 wifi [serial]` | phone on the same network as the computer; API at the computer's IP |
| `./dev.sh android [serial]` | `.\dev.ps1 android [serial]` | phone or emulator; API through an `adb reverse` tunnel |
| `./dev.sh linux` | – | desktop app on Linux |
| `./dev.sh backend` | `.\dev.ps1 backend` | backend only (migrations, start, demo data) |

`serial` is the identifier from `adb devices`. If Windows blocks scripts: `powershell -ExecutionPolicy Bypass -File dev.ps1`.

### Manually

**1. Backend** (in a separate terminal):

```bash
cd backend
cp .env.example .env              # Windows: copy .env.example .env
uv sync
uv run alembic upgrade head       # after every git pull
uv run fastapi dev app/main.py --host 0.0.0.0
```

Run a single process (the chat keeps connections in memory). Swagger: http://localhost:8000/docs, tests: `uv run pytest`.

**2. Demo data** (once, from the project root; does nothing if the database already contains artworks):

```bash
uv run --project backend python scripts/faker.py --images-dir backend/data/met_paintings
```

**3. App**:

```bash
cd mobile
cp .env.example .env              # Windows: copy .env.example .env
flutter pub get
dart run build_runner build       # after every git pull
```

Then one of the following:

```bash
# Linux desktop
flutter run -d linux --dart-define=API_BASE_URL=http://localhost:8000

# Emulator or phone over adb: tunnel to the backend, then run
adb -s <serial> reverse tcp:8000 tcp:8000
flutter run -d <serial> --dart-define=API_BASE_URL=http://localhost:8000

# Phone over Wi-Fi (same network); <ip> is the computer's address
flutter run -d <serial> --dart-define=API_BASE_URL=http://<ip>:8000
```

The API address can also be set in `mobile/.env` (`API_BASE_URL`); `--dart-define` overrides it and is set at compile time, so after changing it you need to run the app again (a hot restart is not enough).

In the emulator we use `adb reverse` instead of the `10.0.2.2` address, because the emulator's network silently drops long-lived WebSocket connections, which the live chat relies on.

Deploying the backend to a server: `backend/DEPLOYING.md`.

### API client (after changing endpoints)

```bash
cd backend && uv run python -m scripts.export_openapi   # writes backend/openapi.json
cd ../mobile
dart run swagger_parser                                  # generates lib/core/api/generated/
dart run build_runner build
```
