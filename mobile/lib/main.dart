import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

// localhost works on Linux, and on Android devices after `adb reverse tcp:8000 tcp:8000`.
const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8000');

void main() => runApp(const ProviderScope(child: App()));
