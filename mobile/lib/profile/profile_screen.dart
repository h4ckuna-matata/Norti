import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../ui/ui.dart';

final profileProvider = FutureProvider.family<ProfileOut, String>(
  (ref, id) => ref.watch(apiProvider).profiles.getProfile(profileId: id),
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, required this.profileId});

  final String profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppIconButton(icon: Icons.arrow_back, tooltip: 'Wróć', onPressed: () => Navigator.pop(context), color: ink),
        Expanded(
          child: AsyncView(
            value: ref.watch(profileProvider(profileId)),
            data: (profile) => _ProfileBody(profile: profile),
            onRetry: () => ref.invalidate(profileProvider(profileId)),
            errorText: 'Nie udało się pobrać profilu. Spróbuj ponownie.',
          ),
        ),
      ]),
    ),
  );
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile});

  final ProfileOut profile;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Space.xl),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(profile.displayName, style: display(24, weight: 600)),
      Text('@${profile.username}', style: mono(13, color: inkSoft)),
      const SizedBox(height: Space.xl),
      AppButton(label: 'Napisz', onPressed: () => context.push('/chats/${profile.id}')),
    ]),
  );
}
