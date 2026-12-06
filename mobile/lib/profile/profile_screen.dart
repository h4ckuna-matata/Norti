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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMine = ref.watch(meProvider).value?.id == profileId;
    return Scaffold(
      body: Stack(
        children: [
          AsyncView(
            value: ref.watch(profilePageProvider(profileId)),
            data: (page) => ProfileView(
              profile: page.profile,
              works: page.works,
              actions: (style) => isMine
                  ? ProfileButton(
                      style: style,
                      filled: false,
                      icon: Icons.tune,
                      label: 'Edytuj profil',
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
                          label: 'Napisz',
                          onPressed: () => context.push('/chats/$profileId'),
                        ),
                      ],
                    ),
            ),
            onRetry: () {
              ref.invalidate(profileProvider(profileId));
              ref.invalidate(profileWorksProvider(profileId));
            },
            errorText: 'Nie udało się pobrać profilu. Spróbuj ponownie.',
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Space.s),
              child: DecoratedBox(
                decoration: const BoxDecoration(color: scrim, shape: BoxShape.circle),
                child: AppIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Wróć',
                  onPressed: () => context.pop(),
                  color: paper,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
