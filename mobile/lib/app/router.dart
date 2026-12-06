import 'package:go_router/go_router.dart';

import '../auth/login_screen.dart';
import '../chat/chat_screen.dart';
import '../chat/inbox_screen.dart';
import '../feed/feed_screen.dart';
import '../profile/profile_screen.dart';
import '../wallpaper/wallpaper_settings_screen.dart';

GoRouter createRouter(String initialLocation) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/', builder: (context, state) => const FeedScreen()),
    GoRoute(path: '/settings', builder: (context, state) => const WallpaperSettingsScreen()),
    GoRoute(path: '/chats', builder: (context, state) => const InboxScreen()),
    GoRoute(
      path: '/chats/:id',
      builder: (context, state) =>
          ChatScreen(profileId: state.pathParameters['id']!, artworkId: state.uri.queryParameters['artwork']),
    ),
    GoRoute(path: '/profile/:id', builder: (context, state) => ProfileScreen(profileId: state.pathParameters['id']!)),
  ],
);
