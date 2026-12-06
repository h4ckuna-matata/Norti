import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../feed/feed_city.dart';
import '../profile/profile_provider.dart';
import '../ui/ui.dart';

// >------------------------------------------------------------------- Constants
// Flutter's drawer settles in about 246 ms; switch screens once it is shut.
const _drawerClose = Duration(milliseconds: 250);

/// Hamburger that opens the drawer of the nearest Scaffold.
class MenuButton extends StatelessWidget {
  const MenuButton({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => AppIconButton(
    icon: Icons.menu,
    tooltip: context.l10n.drawerMenu,
    onPressed: () => Scaffold.of(context).openDrawer(),
    color: color,
  );
}

/// Side menu of the main sections; [current] is the route path of the open one.
class AppDrawer extends ConsumerStatefulWidget {
  const AppDrawer({super.key, required this.current});

  final String current;

  @override
  ConsumerState<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends ConsumerState<AppDrawer> {
  var _isSigningOut = false;

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    final auth = ref.read(apiProvider).auth;
    var serverSignOutFailed = false;

    try {
      await auth.signOut();
    } on DioException {
      serverSignOutFailed = true;
    }

    try {
      await ref.read(tokenProvider.notifier).set(null);
    } on PlatformException {
      if (!mounted) return;
      setState(() => _isSigningOut = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.drawerSignOutLocalFailed)));
      return;
    }

    if (!mounted) return;
    if (serverSignOutFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.drawerSignOutServerFailed)),
      );
    }
    context.go('/login');
  }

  void _open(String path) {
    final router = GoRouter.of(context); // the drawer is gone by the time the delay ends
    Navigator.pop(context);
    if (path != widget.current) Future.delayed(_drawerClose, () => router.go(path));
  }

  // Settings and profiles are pushed on top so their back button returns here.
  void _push(String path) {
    final router = GoRouter.of(context);
    Navigator.pop(context);
    Future.delayed(_drawerClose, () => router.push(path));
  }

  /// After a pick, shows the re-centered feed.
  Future<void> _pickCity() async {
    if (await pickFeedCity(context, ref) && mounted) _open('/');
  }

  Widget _section(IconData icon, String label, String path) =>
      _Item(icon: icon, label: label, big: true, selected: path == widget.current, onTap: () => _open(path));

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider).value;
    final t = context.l10n;
    final myProfile = me == null ? null : () => _push('/profile/${me.id}');
    return Drawer(
      backgroundColor: context.colors.paper,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(me, myProfile),
                    const SizedBox(height: Space.xl),
                    _divider(),
                    _section(Icons.image_outlined, t.drawerArtworks, '/'),
                    _section(Icons.forum_outlined, t.drawerChats, '/chats'),
                    _Item(
                      icon: Icons.add_a_photo_outlined,
                      label: t.drawerAddArtwork,
                      big: true,
                      onTap: () => _push('/upload'),
                    ),
                    _divider(),
                    const SizedBox(height: Space.s),
                    _Item(
                      icon: Icons.place_outlined,
                      label: t.drawerFeedCity,
                      detail: feedCityName(ref) ?? t.drawerAllPoland,
                      onTap: _pickCity,
                    ),
                    _Item(icon: Icons.search, label: t.drawerSearchPeople, onTap: () => _push('/search')),
                    _Item(icon: Icons.person_outline, label: t.drawerMyProfile, onTap: myProfile),
                    _Item(icon: Icons.wallpaper_outlined, label: t.drawerWallpaper, onTap: () => _push('/settings')),
                    const Spacer(),
                    _toolbar(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Divider(color: context.colors.inkSoft, thickness: 0.5, height: 1);

  Widget _header(ProfileOut? me, VoidCallback? onTap) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.s),
      child: Row(
        spacing: Space.m,
        children: [
          if (me != null) Avatar(name: me.displayName, size: 48, image: ref.watch(mediaImageProvider(me.avatarUrl))),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(me?.displayName ?? '', style: context.display(22, weight: 600)),
                Text(me == null ? '' : '@${me.username}', style: context.mono(12)),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _toolbar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.s),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        AppIconButton(icon: Icons.wallpaper_outlined, tooltip: context.l10n.drawerWallpaper, onPressed: () => _push('/settings')),
        AppIconButton(icon: Icons.accessibility_new, tooltip: context.l10n.a11yTitle, onPressed: () => _push('/accessibility')),
        AppIconButton(
          icon: Icons.auto_awesome_outlined,
          tooltip: context.l10n.drawerEditProfile,
          onPressed: () => _push('/profile/edit'),
        ),
        AppIconButton(
          icon: _isSigningOut ? Icons.hourglass_top : Icons.logout,
          tooltip: _isSigningOut ? context.l10n.drawerSigningOut : context.l10n.drawerSignOut,
          onPressed: _isSigningOut ? null : _signOut,
        ),
      ],
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.big = false,
    this.detail,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final bool big;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? context.colors.ink.withValues(alpha: 0.35) : context.colors.ink;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.xl),
      minTileHeight: big ? 72 : null,
      leading: Icon(icon, color: color, size: big ? 28 : null),
      title: Text(
        label,
        style: context.display(big ? 20 : 17, weight: selected ? 700 : 500).copyWith(color: color),
      ),
      subtitle: detail == null ? null : Text(detail!, style: context.mono(12)),
      tileColor: selected ? context.colors.ink.withValues(alpha: 0.06) : null,
      onTap: onTap,
    );
  }
}
