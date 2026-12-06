import 'package:material_ui/material_ui.dart';

import '../../core/api/generated/api.dart';
import '../../ui/ui.dart';
import '../profile_style.dart';
import '../profile_view.dart';

// >------------------------------------------------------------------- Constants
const _phoneWidth = 390.0;
const _scale = 0.56;
const _frame = 6.0;

/// The real profile page, shrunk into a phone frame; it scrolls and follows every change live.
class EditPreview extends StatelessWidget {
  const EditPreview({super.key, required this.profile, required this.works, required this.controller});

  final ProfileOut profile;
  final List<ArtworkOut> works;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final height = box.maxHeight - Space.l;
      final accentColor = ProfileStyle.of(profile.theme).accent;
      return Stack(
        alignment: Alignment.topCenter,
        children: [
          // A soft glow of the context.colors.accent color behind the phone.
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 420),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.75,
                  colors: [accentColor.withValues(alpha: 0.28), accentColor.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: Space.l),
            child: Container(
              width: _phoneWidth * _scale + _frame * 2,
              height: height,
              padding: const EdgeInsets.fromLTRB(_frame, _frame, _frame, 0),
              decoration: const BoxDecoration(
                color: OnPhoto.dark, // phone mockup frame
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 10))],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: FittedBox(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: _phoneWidth,
                    height: (height - _frame) / _scale,
                    // No heroes: the same tags live on the profile screen under this one.
                    child: HeroMode(
                      enabled: false,
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: ProfileView(profile: profile, works: works, controller: controller, allowPlain: false),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
