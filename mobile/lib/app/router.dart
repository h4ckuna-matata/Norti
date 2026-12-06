import 'package:go_router/go_router.dart';

import '../feed/feed_screen.dart';
import '../wall/photo_wall_screen.dart';
import '../wall/wall_view.dart';

final router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const FeedScreen()),
    GoRoute(
      path: '/wall',
      builder: (context, state) {
        final args = state.extra! as WallArgs;
        return PhotoWallScreen(work: args.work, image: args.image);
      },
    ),
  ],
);
