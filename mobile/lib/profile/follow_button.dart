import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../feed/feed_provider.dart';
import '../ui/ui.dart';
import 'profile_button.dart';
import 'profile_provider.dart';
import 'profile_style.dart';

/// Follows or unfollows [profile]; afterwards the profile and the feed reload.
class FollowButton extends ConsumerStatefulWidget {
  const FollowButton({super.key, required this.profile, required this.style});

  final ProfileOut profile;
  final ProfileStyle style;

  @override
  ConsumerState<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends ConsumerState<FollowButton> {
  var _busy = false;

  Future<void> _toggle() async {
    final follows = ref.read(apiProvider).follows;
    final id = widget.profile.id;
    final t = context.l10n;
    setState(() => _busy = true);
    try {
      widget.profile.isFollowed ? await follows.unfollowProfile(profileId: id) : await follows.followProfile(profileId: id);
      ref.invalidate(feedProvider);
      ref.invalidate(profileProvider(id));
      await ref.read(profileProvider(id).future); // stay busy until the new state is in, so the label never flips back
    } on DioException catch (e) {
      _toast(e.response?.statusCode == 401 ? t.profileFollowSignIn : t.profileFollowError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final following = widget.profile.isFollowed;
    return ProfileButton(
      style: widget.style,
      filled: !following,
      icon: following ? Icons.check : Icons.person_add_alt,
      label: following ? context.l10n.profileFollowing : context.l10n.profileFollow,
      onPressed: _busy ? null : _toggle,
    );
  }
}
