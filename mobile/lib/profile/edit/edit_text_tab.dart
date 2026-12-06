import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/api/generated/api.dart';
import '../../ui/ui.dart';
import '../profile_provider.dart';
import '../profile_shapes.dart';
import '../profile_style.dart';
import 'edit_widgets.dart';

// >------------------------------------------------------------------- Constants
const maxLinks = 3;

/// Pictures, name, texts, commissions and links.
class EditTextTab extends StatefulWidget {
  const EditTextTab({
    super.key,
    required this.profile,
    required this.onChanged,
    required this.onAvatarTap,
    required this.onBannerTap,
  });

  final ProfileOut profile;
  final ValueChanged<ProfileOut> onChanged;
  final VoidCallback onAvatarTap;
  final VoidCallback onBannerTap;

  @override
  State<EditTextTab> createState() => _EditTextTabState();
}

class _EditTextTabState extends State<EditTextTab> {
  late final p = widget.profile;
  late final _name = TextEditingController(text: p.displayName);
  late final _username = TextEditingController(text: p.username);
  late final _headline = TextEditingController(text: p.headline ?? '');
  late final _affiliation = TextEditingController(text: p.affiliation ?? '');
  late final _bio = TextEditingController(text: p.bio ?? '');
  late final _links = [
    for (var i = 0; i < maxLinks; i++) TextEditingController(text: i < p.links.length ? p.links[i] : ''),
  ];

  @override
  void dispose() {
    for (final c in [_name, _username, _headline, _affiliation, _bio, ..._links]) {
      c.dispose();
    }
    super.dispose();
  }

  void _emit() => widget.onChanged(
    widget.profile.copyWith(
      displayName: _name.text,
      username: _username.text.trim(),
      headline: _headline.text,
      affiliation: _affiliation.text,
      bio: _bio.text,
      links: [
        for (final c in _links)
          if (c.text.trim().isNotEmpty) c.text.trim(),
      ],
    ),
  );

  Widget _field(TextEditingController c, String label, {int? max, String? hint, int lines = 1, String? prefix}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: Space.m),
        child: TextField(
          controller: c,
          onChanged: (_) => _emit(),
          maxLength: max,
          minLines: lines,
          maxLines: lines == 1 ? 1 : lines + 3,
          style: context.display(16),
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixText: prefix,
            labelStyle: context.mono(13),
            hintStyle: context.mono(13, color: context.colors.inkSoft.withValues(alpha: 0.5)),
            counterStyle: context.mono(10),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xl * 2),
      children: [
        EditGroup(
          title: t.profilePictures,
          hint: t.profilePicturesHint,
          child: _Pictures(profile: widget.profile, onAvatarTap: widget.onAvatarTap, onBannerTap: widget.onBannerTap),
        ),
        EditGroup(
          title: t.profileAboutYou,
          child: Column(
            children: [
              _field(_name, t.profileName, max: 60),
              _field(_username, t.profileUsername, prefix: '@', hint: t.profileUsernameHint),
              _field(_headline, t.profileHeadline, max: 80, hint: t.profileHeadlineHint),
              _field(_affiliation, t.profileAffiliation, max: 80, hint: t.profileAffiliationHint),
              _field(_bio, t.profileSectionBio, max: 500, lines: 3),
            ],
          ),
        ),
        EditGroup(
          title: t.profileHomeCity,
          hint: t.profileHomeCityHint,
          child: _HomeCity(profile: widget.profile, onChanged: widget.onChanged),
        ),
        EditGroup(
          title: t.profileCommissions,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: widget.profile.openForCommissions,
            activeTrackColor: context.colors.accent,
            onChanged: (v) => widget.onChanged(widget.profile.copyWith(openForCommissions: v)),
            title: Text(t.profileOpenForCommissions, style: context.display(16, weight: 500)),
            subtitle: Text(t.profileCommissionsHint, style: context.mono(11)),
          ),
        ),
        EditGroup(
          title: t.profileSectionLinks,
          hint: t.profileLinksHint(maxLinks),
          child: Column(
            children: [for (final (i, c) in _links.indexed) _field(c, t.profileLinkField(i + 1), hint: 'https://')],
          ),
        ),
      ],
    );
  }
}

/// Home city picker; the feed is centered on it.
class _HomeCity extends ConsumerWidget {
  const _HomeCity({required this.profile, required this.onChanged});

  final ProfileOut profile;
  final ValueChanged<ProfileOut> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cities = ref.watch(citiesProvider).value ?? const <CityOut>[];
    return DropdownButtonFormField<int>(
      // Cities load after the tab opens; the key re-reads the initial value once they are in.
      key: ValueKey(cities.length),
      initialValue: cities.any((c) => c.id == profile.homeCityId) ? profile.homeCityId : null,
      icon: Icon(Icons.expand_more, color: context.colors.ink),
      dropdownColor: context.colors.paper,
      style: context.display(16),
      decoration: InputDecoration(
        labelText: context.l10n.profileCity,
        hintText: context.l10n.profileCityHint,
        labelStyle: context.mono(13),
        hintStyle: context.mono(13, color: context.colors.inkSoft.withValues(alpha: 0.5)),
        prefixIcon: Icon(Icons.place_outlined, color: context.colors.ink, size: 20),
      ),
      items: [for (final c in cities) DropdownMenuItem(value: c.id, child: Text(c.name))],
      onChanged: (id) => onChanged(profile.copyWith(homeCityId: id)),
    );
  }
}

/// Banner with the avatar over its edge, like on the profile; each opens its own options.
class _Pictures extends ConsumerWidget {
  const _Pictures({required this.profile, required this.onAvatarTap, required this.onBannerTap});

  final ProfileOut profile;
  final VoidCallback onAvatarTap;
  final VoidCallback onBannerTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ProfileStyle.of(profile.theme);
    final banner = ref.watch(mediaImageProvider(profile.bannerUrl));
    final avatar = ref.watch(mediaImageProvider(profile.avatarUrl));
    return SizedBox(
      height: 170,
      child: Stack(
        children: [
          GestureDetector(
            onTap: onBannerTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [style.accent, Color.lerp(style.accent, style.bg, 0.55)!]),
                  image: banner == null ? null : DecorationImage(image: banner, fit: BoxFit.cover),
                ),
                alignment: Alignment.topRight,
                padding: const EdgeInsets.all(Space.s),
                child: _Badge(icon: Icons.panorama_outlined, label: context.l10n.profileBanner),
              ),
            ),
          ),
          Positioned(
            left: Space.l,
            bottom: 0,
            child: GestureDetector(
              onTap: onAvatarTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox.square(
                    dimension: 96,
                    child: CustomPaint(
                      painter: _Outline(profile.theme.avatarShape, context.colors.paper),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: PathClip(
                          path: (s) => avatarPath(profile.theme.avatarShape, s),
                          child: avatar == null
                              ? ColoredBox(
                                  color: style.accent,
                                  child: Icon(Icons.person, size: 44, color: style.onAccent),
                                )
                              : Image(image: avatar, fit: BoxFit.cover, width: 96, height: 96),
                        ),
                      ),
                    ),
                  ),
                  const Positioned(right: -4, bottom: 2, child: _Badge(icon: Icons.photo_camera_outlined)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Outline extends CustomPainter {
  _Outline(this.shape, this.color);

  final ProfileThemeAvatarShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(avatarPath(shape, size), Paint()..color = color);

  @override
  bool shouldRepaint(_Outline old) => old.shape != shape || old.color != color;
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, this.label});

  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: label == null ? 7 : 10, vertical: 6),
    decoration: BoxDecoration(color: context.colors.ink, borderRadius: BorderRadius.circular(100)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(icon, size: 16, color: context.colors.paper),
        if (label != null) Text(label!, style: context.mono(11, color: context.colors.paper)),
      ],
    ),
  );
}
