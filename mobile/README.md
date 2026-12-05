# artapp — mobile app (Flutter)

## First run

```bash
cd mobile
flutter pub get
cp .env.example .env          # Windows: copy .env.example .env
dart run build_runner build   # generates *.g.dart and *.freezed.dart
flutter run
```

The app won't build without `.env` (it's listed as an asset in `pubspec.yaml`).
`API_BASE_URL=http://10.0.2.2:8000` works on the Android emulator; on a physical phone use your computer's IP on the same network, e.g. `http://192.168.1.20:8000`.

The backend must be running (see the root `README.md`).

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
cd backend && python -m scripts.export_openapi   # backend/openapi.json
cd ../mobile
dart run swagger_parser                          # openapi.json → lib/core/api/generated/
dart run build_runner build
```

Don't edit anything in `lib/core/api/generated/` by hand.

## Common problems

- `Target of URI hasn't been generated: '...g.dart'` → run `dart run build_runner build`.
- `The asset file '.env' doesn't exist` → `cp .env.example .env`.
- The app can't reach the backend → check `API_BASE_URL` and that uvicorn runs with `--host 0.0.0.0`.
