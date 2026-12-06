import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_drawer.dart';
import '../ui/ui.dart';
import 'artwork_page.dart';
import 'feed_provider.dart';

/// One artwork full screen, as in the feed; opened from the widget or the wallpaper settings.
class ArtworkScreen extends ConsumerStatefulWidget {
  const ArtworkScreen({super.key, required this.artworkId});

  final String artworkId;

  @override
  ConsumerState<ArtworkScreen> createState() => _ArtworkScreenState();
}

class _ArtworkScreenState extends ConsumerState<ArtworkScreen> {
  var _chromeHidden = false;
  var _zoomed = false;

  @override
  Widget build(BuildContext context) {
    final provider = artworkProvider(widget.artworkId);
    return Scaffold(
      drawer: const AppDrawer(current: '/artwork'),
      body: ColoredBox(
        color: OnPhoto.dark,
        child: AsyncView(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          errorText: context.l10n.feedLoadFailed,
          data: (work) => ArtworkPage(
            work: work,
            index: 0,
            count: 1,
            chromeHidden: _chromeHidden,
            zoomed: _zoomed,
            onToggleChrome: () => setState(() => _chromeHidden = !_chromeHidden),
            onZoomChanged: (zoomed) => setState(() {
              _zoomed = zoomed;
              if (!zoomed) _chromeHidden = false;
            }),
          ),
        ),
      ),
    );
  }
}
