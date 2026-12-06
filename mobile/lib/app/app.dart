import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../accessibility/a11y_settings.dart';
import '../core/api.dart';
import '../ui/ui.dart';
import '../wallpaper/wallpaper_service.dart';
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
  void initState() {
    super.initState();
    WallpaperService.onOpenArtwork(_openArtwork);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WallpaperService.takeLaunchArtwork().then((id) {
        if (id != null) _openArtwork(id);
      });
    });
  }

  // Pushed over the current screen, so Back returns to it (the feed on a cold start).
  void _openArtwork(String id) {
    if (ref.read(tokenProvider) == null) return;
    _router.push('/artwork/$id');
  }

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
