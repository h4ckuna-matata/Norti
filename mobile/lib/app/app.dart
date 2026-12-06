import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'router.dart';

class App extends StatefulWidget {
  const App({super.key, this.initialLocation = '/'});

  final String initialLocation;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final _router = createRouter(widget.initialLocation);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'artapp',
      theme: appLight,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}
