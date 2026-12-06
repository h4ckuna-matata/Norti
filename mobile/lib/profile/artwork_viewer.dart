import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../feed/artwork_format.dart';
import '../ui/ui.dart';
import 'profile_button.dart';
import 'profile_provider.dart';
import 'profile_style.dart';

/// Opens one work full screen in the profile's colors, flying the tile in with [heroTag].
void openArtwork(
  BuildContext context, {
  required ArtworkOut work,
  required ProfileStyle style,
  required String heroTag,
}) => Navigator.of(context).push(
  PageRouteBuilder<void>(
    opaque: false,
    transitionDuration: Motion.grow,
    reverseTransitionDuration: Motion.grow,
    pageBuilder: (_, _, _) => ArtworkViewer(work: work, style: style, heroTag: heroTag),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
  ),
);

class ArtworkViewer extends ConsumerWidget {
  const ArtworkViewer({super.key, required this.work, required this.style, required this.heroTag});

  final ArtworkOut work;
  final ProfileStyle style;
  final String heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(mediaImageProvider(work.imageUrl));
    final isMine = ref.watch(meProvider).value?.id == work.artist.id;
    return Scaffold(
      backgroundColor: style.bg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AppIconButton(
                icon: Icons.close,
                tooltip: context.l10n.commonClose,
                onPressed: () => Navigator.pop(context),
                color: style.text,
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                maxScale: 5,
                child: Center(
                  child: Hero(
                    tag: heroTag,
                    child: image == null ? const SizedBox() : TrueColors(child: Image(image: image, fit: BoxFit.contain)),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.xs,
                children: [
                  Text(titleOf(context.l10n, work), style: style.heading(24)),
                  Text('${sizeLine(work)} · ${priceLine(context.l10n, work)}', style: style.label(12)),
                  if (!isMine) ...[
                    const SizedBox(height: Space.m),
                    ProfileButton(
                      style: style,
                      icon: Icons.chat_bubble_outline,
                      label: context.l10n.profileMessageAboutWork,
                      onPressed: () {
                        Navigator.pop(context);
                        context.push(chatAboutWork(work));
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
