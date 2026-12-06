import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../ui/ui.dart';
import 'follow_button.dart';
import 'profile_button.dart';
import 'profile_provider.dart';
import 'profile_view.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, required this.profileId});

  final String profileId;

  // Refreshing the dependencies rebuilds profilePageProvider; refreshing only it would reuse their cached values.
  Future<void> _reload(WidgetRef ref) async {
    await (ref.refresh(profileProvider(profileId).future), ref.refresh(profileWorksProvider(profileId).future)).wait;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMine = ref.watch(meProvider).value?.id == profileId;
    return Scaffold(
      body: Stack(
        children: [
          AsyncView(
            value: ref.watch(profilePageProvider(profileId)),
            // Pull to refresh reloads the page's dependencies; keep the profile on screen meanwhile.
            keepDataOnReload: true,
            data: (page) => RefreshIndicator(
              color: context.colors.ink,
              onRefresh: () => _reload(ref),
              child: ProfileView(
                profile: page.profile,
                works: page.works,
                actions: (style) => isMine
                    ? ProfileButton(
                        style: style,
                        filled: false,
                        icon: Icons.tune,
                        label: context.l10n.profileEdit,
                        onPressed: () => context.push('/profile/edit'),
                      )
                    : Wrap(
                        spacing: Space.s,
                        runSpacing: Space.s,
                        children: [
                          FollowButton(profile: page.profile, style: style),
                          ProfileButton(
                            style: style,
                            filled: false,
                            icon: Icons.chat_bubble_outline,
                            label: context.l10n.profileMessage,
                            onPressed: () => context.push('/chats/$profileId'),
                          ),
                        ],
                      ),
              ),
            ),
            onRetry: () => _reload(ref),
            errorText: context.l10n.profileLoadError,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Space.s),
              child: DecoratedBox(
                decoration: const BoxDecoration(color: OnPhoto.scrim, shape: BoxShape.circle),
                child: AppIconButton(
                  icon: Icons.arrow_back,
                  tooltip: context.l10n.commonBack,
                  onPressed: () => context.pop(),
                  color: OnPhoto.light,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
