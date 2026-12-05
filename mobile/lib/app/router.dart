import 'package:go_router/go_router.dart';

import '../auth/login_screen.dart';
import '../feed/feed_screen.dart';

GoRouter createRouter(String initialLocation) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/', builder: (context, state) => const FeedScreen()),
  ],
);
