import 'package:go_router/go_router.dart';

import '../auth/login_screen.dart';
import '../feed/feed_screen.dart';

final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/', builder: (context, state) => const FeedScreen()),
  ],
);
