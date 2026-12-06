import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'accessibility/a11y_settings.dart';
import 'app/app.dart';
import 'core/api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fits ~7 decoded full-size artworks: the feed's neighbors plus the ones just left.
  PaintingBinding.instance.imageCache.maximumSizeBytes = 200 << 20;
  await dotenv.load(fileName: '.env');
  const fromDefine = String.fromEnvironment('API_BASE_URL');
  final baseUrl = resolveApiBaseUrl(
    dartDefine: fromDefine,
    dotenvValue: dotenv.env['API_BASE_URL'],
  );
  const secureStorage = FlutterSecureStorage();
  final saved = await secureStorage.read(key: authTokenKey);
  final token = saved != null && saved.isNotEmpty ? saved : null;
  // Read before the first frame, so the app does not flash the wrong theme.
  final a11y = A11ySettings.read(await SharedPreferences.getInstance());

  runApp(
    ProviderScope(
      overrides: [
        baseUrlProvider.overrideWithValue(baseUrl),
        secureStorageProvider.overrideWithValue(secureStorage),
        tokenProvider.overrideWith(() => TokenNotifier(token)),
        a11yProvider.overrideWith(() => A11yNotifier(a11y)),
      ],
      child: App(initialLocation: token != null ? '/' : '/login'),
    ),
  );
}
