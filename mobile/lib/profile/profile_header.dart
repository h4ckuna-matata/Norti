import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'profile_provider.dart';
import 'profile_shapes.dart';
import 'profile_style.dart';

// >------------------------------------------------------------------- Constants
const bannerHeight = 260.0;
const avatarSize = 116.0;
const _ring = 5.0;

/// Banner that drifts slower than the page and stretches on overscroll; [offset] is the scroll offset.
class ProfileBanner extends ConsumerWidget {
  const ProfileBanner({super.key, required this.path, required this.style, required this.offset});

  final String? path;
  final ProfileStyle style;
  final double offset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(mediaImageProvider(path));
    final stretch = offset < 0 ? -offset : 0.0;
    return SizedBox(
      height: bannerHeight,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        maxHeight: bannerHeight + stretch,
        child: Transform.translate(
          offset: Offset(0, offset > 0 ? offset * 0.45 : 0),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Stops short of the bottom: scaled down, the image's last row would show as a seam.
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: image == null
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [style.accent, Color.lerp(style.accent, style.bg, 0.55)!],
                          ),
                        ),
                      )
                    : TrueColors(
                        child: Image(
                          image: image,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                          errorBuilder: (_, _, _) => const SizedBox(),
                        ),
                      ),
              ),
              // The banner melts into the page instead of ending on a hard edge.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    // Solid for the last pixels, so no seam shows when the page is scaled.
                    stops: const [0, 0.55, 0.96, 1],
                    colors: [style.bg.withValues(alpha: 0), style.bg.withValues(alpha: 0.1), style.bg, style.bg],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Avatar cut to the theme's shape, with a ring in the page color so it lifts off the banner.
class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({super.key, required this.profile, required this.style, this.size = avatarSize});

  final ProfileOut profile;
  final ProfileStyle style;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(mediaImageProvider(profile.avatarUrl));
    final shape = style.theme.avatarShape;
    final name = profile.displayName;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(shape, style.bg),
        child: Padding(
          padding: const EdgeInsets.all(_ring),
          child: PathClip(
            path: (s) => avatarPath(shape, s),
            child: image != null
                ? TrueColors(child: Image(image: image, fit: BoxFit.cover, width: size, height: size, gaplessPlayback: true))
                : ColoredBox(
                    color: style.accent,
                    child: Center(
                      child: Text(
                        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                        style: style.heading(size * 0.42, weight: 700, color: style.onAccent),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.shape, this.color);

  final ProfileThemeAvatarShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(avatarPath(shape, size), Paint()..color = color);

  @override
  bool shouldRepaint(_RingPainter old) => old.shape != shape || old.color != color;
}

/// Name, handle, headline, home city, school line and counts.
class ProfileIdentity extends ConsumerWidget {
  const ProfileIdentity({super.key, required this.profile, required this.works, required this.style});

  final ProfileOut profile;
  final List<ArtworkOut> works;
  final ProfileStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(cityNameProvider(profile.homeCityId));
    final headline = filled(profile.headline);
    final affiliation = filled(profile.affiliation);
    final forSale = forSaleOf(works).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(profile.displayName, style: style.heading(38, weight: 700)),
        const SizedBox(height: Space.xs),
        Text('@${profile.username}', style: style.label(13)),
        if (headline != null) ...[
          const SizedBox(height: Space.m),
          Text(headline, style: style.body(19, weight: 500, color: style.text)),
        ],
        const SizedBox(height: Space.m),
        Wrap(
          spacing: Space.l,
          runSpacing: Space.s,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (city != null) _Meta(icon: Icons.place_outlined, text: city, style: style),
            if (affiliation != null) _Meta(icon: Icons.school_outlined, text: affiliation, style: style),
            _Meta(icon: Icons.brush_outlined, text: '${works.length} ${_works(works.length)}', style: style),
            if (forSale > 0) _Meta(icon: Icons.sell_outlined, text: '$forSale na sprzedaż', style: style),
            if (profile.followersCount > 0)
              _Meta(icon: Icons.people_outline, text: _followers(profile.followersCount), style: style),
          ],
        ),
      ],
    );
  }
}

String _works(int n) => n == 1
    ? 'praca'
    : (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 12 || n % 100 > 14))
    ? 'prace'
    : 'prac';

String _followers(int n) => n == 1 ? '1 obserwujący' : '$n obserwujących';

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, required this.style});

  final IconData icon;
  final String text;
  final ProfileStyle style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Icon(icon, size: 15, color: style.soft),
      Flexible(child: Text(text, style: style.label(12))),
    ],
  );
}

/// "Open for commissions" pill with a softly pulsing dot.
class CommissionBadge extends StatefulWidget {
  const CommissionBadge({super.key, required this.style});

  final ProfileStyle style;

  @override
  State<CommissionBadge> createState() => _CommissionBadgeState();
}

class _CommissionBadgeState extends State<CommissionBadge> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    return DecoratedBox(
      decoration: BoxDecoration(color: style.accent, borderRadius: BorderRadius.circular(100)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.s,
          children: [
            FadeTransition(
              opacity: Tween(begin: 0.35, end: 1.0).animate(_pulse),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: style.onAccent, shape: BoxShape.circle),
              ),
            ),
            Text('Przyjmuję zlecenia', style: style.label(11, color: style.onAccent)),
          ],
        ),
      ),
    );
  }
}
