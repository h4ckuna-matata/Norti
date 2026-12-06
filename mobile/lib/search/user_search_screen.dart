import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../profile/profile_provider.dart';
import '../ui/ui.dart';
import 'user_search_provider.dart';

// >------------------------------------------------------------------- Constants
const _debounce = Duration(milliseconds: 300);

/// Finds people by part of their @handle or name; results update while typing.
class UserSearchScreen extends ConsumerStatefulWidget {
  const UserSearchScreen({super.key});

  @override
  ConsumerState<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends ConsumerState<UserSearchScreen> {
  Timer? _timer;
  var _query = '';

  void _onChanged(String text) {
    _timer?.cancel();
    _timer = Timer(_debounce, () => setState(() => _query = text.trim()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Row(
            children: [
              AppIconButton(icon: Icons.arrow_back, tooltip: 'Wróć', onPressed: () => context.pop(), color: context.colors.ink),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: Space.xl),
                  child: TextField(
                    autofocus: true,
                    onChanged: _onChanged,
                    style: context.display(16),
                    decoration: InputDecoration(
                      hintText: 'Szukaj po @nazwie',
                      hintStyle: context.mono(13, color: context.colors.inkSoft.withValues(alpha: 0.5)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(child: _query.isEmpty ? Center(child: Text('Wpisz @nazwę lub imię.', style: context.mono(13))) : _results()),
        ],
      ),
    ),
  );

  Widget _results() => AsyncView(
    value: ref.watch(userSearchProvider(_query)),
    keepDataOnReload: true,
    isEmpty: (list) => list.isEmpty,
    emptyText: 'Nikogo nie znaleziono.',
    data: (list) => ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, i) => _PersonTile(person: list[i]),
    ),
    onRetry: () => ref.invalidate(userSearchProvider(_query)),
    errorText: 'Nie udało się wyszukać. Spróbuj ponownie.',
  );
}

class _PersonTile extends ConsumerWidget {
  const _PersonTile({required this.person});

  final ArtistSummary person;

  @override
  Widget build(BuildContext context, WidgetRef ref) => InkWell(
    onTap: () => context.push('/profile/${person.id}'),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.m),
      child: Row(
        spacing: Space.m,
        children: [
          Avatar(name: person.displayName, image: ref.watch(mediaImageProvider(person.avatarUrl))),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(person.displayName, style: context.display(16, weight: 600), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('@${person.username}', style: context.mono(12), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
