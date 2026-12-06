import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'profile_header.dart';
import 'profile_sections.dart';
import 'profile_shapes.dart';
import 'profile_style.dart';

/// A whole styled profile page. Used by the profile screen and, live, by the editor's preview.
class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.profile, required this.works, this.actions, this.controller, this.allowPlain = true});

  final ProfileOut profile;
  final List<ArtworkOut> works;

  /// Buttons under the name, drawn in the (animating) profile style.
  final Widget Function(ProfileStyle style)? actions;

  /// Lets the editor's preview scroll the page; the view makes its own when null.
  final ScrollController? controller;

  /// False in the editor: the artist must see their real style even with plain profiles on.
  final bool allowPlain;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final _own = widget.controller == null ? ScrollController() : null;

  ScrollController get _scroll => widget.controller ?? _own!;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedProfileStyle(
    theme: widget.profile.theme,
    allowPlain: widget.allowPlain,
    builder: (context, style) => ColoredBox(
      color: style.bg,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: TexturePainter(style.theme.texture, style.text.withValues(alpha: 0.1))),
            ),
          ),
          CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(child: _header(style)),
              SliverList.list(
                children: [
                  for (final section in style.theme.sections)
                    ?profileSection(section, widget.profile, widget.works, style),
                  const SizedBox(height: 96),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _header(ProfileStyle style) => Stack(
    children: [
      ListenableBuilder(
        listenable: _scroll,
        builder: (_, _) => ProfileBanner(
          path: widget.profile.bannerUrl,
          style: style,
          offset: _scroll.hasClients ? _scroll.offset : 0,
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(Space.xl, bannerHeight - avatarSize * 0.6, Space.xl, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Transform.translate(
                  offset: const Offset(-5, 0), // the ring's width, so the picture lines up with the text
                  child: ProfileAvatar(profile: widget.profile, style: style),
                ),
                const Spacer(),
                if (widget.profile.openForCommissions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.s),
                    child: CommissionBadge(style: style),
                  ),
              ],
            ),
            const SizedBox(height: Space.l),
            ProfileIdentity(profile: widget.profile, works: widget.works, style: style),
            if (widget.actions != null) ...[const SizedBox(height: Space.xl), widget.actions!(style)],
          ],
        ),
      ),
    ],
  );
}
