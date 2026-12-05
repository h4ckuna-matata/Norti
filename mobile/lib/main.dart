import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/dio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  // dev.sh passes the address per device; .env stays the default.
  const fromDefine = String.fromEnvironment('API_BASE_URL');
  final dio = await createDio(fromDefine.isNotEmpty ? fromDefine : dotenv.env['API_BASE_URL']!);
  runApp(ProviderScope(
    overrides: [dioProvider.overrideWithValue(dio)],
    child: const App(),
  ));
}
