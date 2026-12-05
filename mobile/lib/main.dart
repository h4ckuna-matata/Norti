import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  const fromDefine = String.fromEnvironment('API_BASE_URL');
  final baseUrl = resolveApiBaseUrl(
    dartDefine: fromDefine,
    dotenvValue: dotenv.env['API_BASE_URL'],
  );
  const secureStorage = FlutterSecureStorage();
  final token = await secureStorage.read(key: authTokenKey);
  final hasToken = token != null && token.isNotEmpty;
  final dio = createDio(baseUrl: baseUrl, token: hasToken ? token : null);

  runApp(
    ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        secureStorageProvider.overrideWithValue(secureStorage),
      ],
      child: App(initialLocation: hasToken ? '/' : '/login'),
    ),
  );
}
