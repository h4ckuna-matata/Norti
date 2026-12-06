import 'package:go_router/go_router.dart';

import '../accessibility/accessibility_screen.dart';
import '../auth/login_screen.dart';
import '../chat/chat_screen.dart';
import '../chat/inbox_screen.dart';
import '../feed/artwork_screen.dart';
import '../feed/feed_screen.dart';
import '../profile/edit/profile_edit_screen.dart';
import '../profile/profile_screen.dart';
import '../search/user_search_screen.dart';
import '../upload/upload_screen.dart';
import '../wall/photo_wall_screen.dart';
import '../wall/wall_view.dart';
import '../wallpaper/wallpaper_settings_screen.dart';

GoRouter createRouter(String initialLocation) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const FeedScreen()),
    ),
    GoRoute(
      path: '/chats',
      pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const InboxScreen()),
    ),
    GoRoute(path: '/settings', builder: (context, state) => const WallpaperSettingsScreen()),
    GoRoute(path: '/accessibility', builder: (context, state) => const AccessibilityScreen()),
    GoRoute(path: '/search', builder: (context, state) => const UserSearchScreen()),
    GoRoute(path: '/upload', builder: (context, state) => const UploadScreen()),
    GoRoute(
      path: '/chats/:id',
      builder: (context, state) =>
          ChatScreen(profileId: state.pathParameters['id']!, artworkId: state.uri.queryParameters['artwork']),
    ),
    // Before /profile/:id, which would take "edit" for an id.
    GoRoute(path: '/profile/edit', builder: (context, state) => const ProfileEditScreen()),
    GoRoute(
      path: '/profile/:id',
      builder: (context, state) => ProfileScreen(profileId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/artwork/:id',
      builder: (context, state) => ArtworkScreen(artworkId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/wall',
      builder: (context, state) {
        final args = state.extra! as WallArgs;
        return PhotoWallScreen(work: args.work, image: args.image);
      },
    ),
  ],
);
