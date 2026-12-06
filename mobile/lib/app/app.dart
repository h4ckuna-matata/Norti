import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../accessibility/a11y_settings.dart';
import '../ui/ui.dart';
import 'router.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key, this.initialLocation = '/'});

  final String initialLocation;

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final _router = createRouter(widget.initialLocation);
  // Keeps the navigation state when the inversion is switched on or off.
  final _appKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(a11yProvider);
    return MaterialApp.router(
      title: 'artapp',
      theme: appLight,
      darkTheme: appDark,
      themeMode: settings.themeMode,
      locale: Locale(settings.language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      builder: (context, child) => _withSettings(context, settings, child!),
    );
  }

  // The extra size multiplies the system font size instead of replacing it.
  Widget _withSettings(BuildContext context, A11ySettings settings, Widget child) {
    final system = MediaQuery.textScalerOf(context).scale(1);
    final scaled = MediaQuery(
      key: _appKey,
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(system * settings.textScale)),
      child: child,
    );
    return settings.invert ? ColorFiltered(colorFilter: invertFilter, child: scaled) : scaled;
  }
}
