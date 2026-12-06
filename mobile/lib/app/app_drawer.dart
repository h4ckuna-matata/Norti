import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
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
    tooltip: 'Menu',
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not clear the saved sign-in.')));
      return;
    }

    if (!mounted) return;
    if (serverSignOutFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signed out on this device, but server sign-out could not be confirmed.')),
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
      _Item(icon: icon, label: label, selected: path == widget.current, onTap: () => _open(path));

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider).value;
    return Drawer(
      backgroundColor: context.colors.paper,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: me == null ? null : () => _push('/profile/${me.id}'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.s),
                  child: Row(
                    spacing: Space.m,
                    children: [
                      if (me != null)
                        Avatar(name: me.displayName, size: 48, image: ref.watch(mediaImageProvider(me.avatarUrl))),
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
              ),
              const SizedBox(height: Space.xl),
              Divider(color: context.colors.inkSoft, thickness: 0.5, height: 1),
              const SizedBox(height: Space.s),
              _section(Icons.image_outlined, 'Artworks', '/'),
              _Item(
                icon: Icons.place_outlined,
                label: 'Feed city',
                detail: feedCityName(ref) ?? 'All of Poland',
                onTap: _pickCity,
              ),
              _section(Icons.forum_outlined, 'Chats', '/chats'),
              _Item(icon: Icons.search, label: 'Search people', onTap: () => _push('/search')),
              _Item(icon: Icons.add_a_photo_outlined, label: 'Add artwork', onTap: () => _push('/upload')),
              _Item(icon: Icons.wallpaper_outlined, label: 'Wallpaper settings', onTap: () => _push('/settings')),
              _Item(icon: Icons.accessibility_new, label: 'Accessibility', onTap: () => _push('/accessibility')),
              _Item(
                icon: Icons.person_outline,
                label: 'My profile',
                onTap: me == null ? null : () => _push('/profile/${me.id}'),
              ),
              _Item(icon: Icons.auto_awesome_outlined, label: 'Edit profile', onTap: () => _push('/profile/edit')),
              _Item(
                icon: _isSigningOut ? Icons.hourglass_top : Icons.logout,
                label: _isSigningOut ? 'Signing out…' : 'Sign out',
                onTap: _isSigningOut ? null : _signOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label, required this.onTap, this.selected = false, this.detail});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? context.colors.ink.withValues(alpha: 0.35) : context.colors.ink;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.xl),
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: context.display(17, weight: selected ? 700 : 500).copyWith(color: color),
      ),
      subtitle: detail == null ? null : Text(detail!, style: context.mono(12)),
      tileColor: selected ? context.colors.ink.withValues(alpha: 0.06) : null,
      onTap: onTap,
    );
  }
}
