# artapp — mobile app (Flutter)

## First run

```bash
cd mobile
cp .env.example .env          # Windows: copy .env.example .env
flutter pub get
dart run build_runner build   # generates *.g.dart and *.freezed.dart
flutter run
```

Set `API_BASE_URL` in `.env` (`--dart-define=API_BASE_URL=...` overrides it). The default, also in `.env.example`, is `http://localhost:8000`: it works on Linux, and on Android (emulator or USB phone) after `adb reverse tcp:8000 tcp:8000`. If your old `.env` says `http://10.0.2.2:8000`, switch it to `localhost`. `./dev.sh linux | android` does all of this for you. For a phone without the cable on the same network (e.g. the laptop on the phone's hotspot) use `./dev.sh wifi`: USB is needed only for the install, the app gets the laptop's current IP.

The live chat (WebSocket) does not work through `10.0.2.2`: the emulator's network drops long-lived connections. Use `adb reverse` instead; the steps and what it does are in the root `README.md`, section "Emulator Androida a czat na żywo".

The backend must be running (see the root `README.md`).
Sign in with an existing username and password or create an account; the app stores the returned bearer token securely for authenticated API requests.

## Wallpapers (Android)

Use the wallpaper action on an artwork to set it as the home-screen wallpaper. The temporary settings shortcut is below sign-out on the feed; there, enable random wallpapers and choose Minutes, Hours, or Days. Intervals range from 15 minutes to 30 days. Enabling the schedule requests an initial random wallpaper update, then Android may defer it or later changes while the app is in the background.

Add the **artapp artwork** widget from the Android launcher to show a rotating artwork with its title and artist. It follows the same interval and continues updating when automatic wallpaper changes are off. When automatic wallpaper changes are on, the widget selects a different artwork; if no alternative is available, it keeps its previous image. Visit Settings once before adding the widget so it can use the configured API address. iOS is not supported.

## Tests

```bash
flutter test                   # feed logic + screenshot comparison
flutter test --update-goldens  # after an intended UI change, rewrites test/goldens/*.png
```

## UI

Shared colors, spacing, text styles and widgets live in `lib/ui/`. `test/goldens/ui_catalog.png` shows them all on one screen.

- Import `ui/ui.dart`; it exports everything (`AppButton`, `AppIconButton`, `InfoRow`, `PageDots`, `onColor`, `showAppSheet`, `AsyncView`, …).
- No `Color(0x…)`, `TextStyle(...)` or `*Button.styleFrom` inside features: use the tokens and widgets from `lib/ui/`.
- A new piece that a second screen could use goes to `lib/ui/`, and into the catalog in `test/ui_test.dart`.

## Generated files

`*.g.dart` and `*.freezed.dart` files are not in the repo (`.gitignore`). Everyone generates them locally:

- after `git pull`, if models or the API client changed,
- after changing any class with `@freezed`, `@JsonSerializable` or `@RestApi`.

```bash
dart run build_runner build   # once
dart run build_runner watch   # continuously while you work
```

The `--delete-conflicting-outputs` flag is no longer needed (build_runner ≥ 2.17 ignores it).

## API client (after backend endpoint changes)

```bash
cd backend && uv run python -m scripts.export_openapi   # backend/openapi.json
cd ../mobile
dart run swagger_parser                          # openapi.json → lib/core/api/generated/
dart run build_runner build
```

Don't edit anything in `lib/core/api/generated/` by hand.

## Common problems

- `Target of URI hasn't been generated: '...g.dart'` → run `dart run build_runner build`.
- The app can't reach the backend → check `--dart-define=API_BASE_URL` and that `fastapi dev` runs with `--host 0.0.0.0`.
