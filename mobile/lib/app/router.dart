import 'package:go_router/go_router.dart';

import '../auth/login_screen.dart';
import '../feed/feed_screen.dart';
import '../profile/profile_screen.dart';

final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/', builder: (context, state) => const FeedScreen()),
    GoRoute(path: '/profile/:id', builder: (context, state) => ProfileScreen(profileId: state.pathParameters['id']!)),
  ],
);
