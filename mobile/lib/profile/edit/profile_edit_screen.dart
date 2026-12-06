import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/api/generated/api.dart';
import '../../feed/feed_provider.dart';
import '../../ui/ui.dart';
import '../profile_provider.dart';
import '../profile_view.dart';
import 'edit_gallery_tab.dart';
import 'edit_preview.dart';
import 'edit_sections_tab.dart';
import 'edit_shapes_tab.dart';
import 'edit_style_tab.dart';
import 'edit_text_tab.dart';
import 'picture_actions.dart';
import 'presets.dart';

// >------------------------------------------------------------------- Constants
// Preview scroll offset where the body sections start, roughly below the header.
const _sectionsOffset = 430.0;
const _tabIcons = [
  Icons.edit_note_rounded,
  Icons.palette_outlined,
  Icons.interests_outlined,
  Icons.grid_view_rounded,
  Icons.reorder_rounded,
];

/// Loads the signed-in profile once (later refreshes must not reset the draft), then edits it.
class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  late var _page = _load();

  Future<ProfilePage> _load() async {
    final me = await ref.read(meProvider.future);
    return ref.read(profilePageProvider(me.id).future);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.paper,
    body: SafeArea(
      child: FutureBuilder(
        future: _page,
        builder: (context, snap) => AsyncView(
          value: snap.hasError
              ? AsyncError<ProfilePage>(snap.error!, snap.stackTrace ?? StackTrace.current)
              : snap.hasData
              ? AsyncData(snap.data!)
              : const AsyncLoading<ProfilePage>(),
          data: (page) => ProfileEditor(page: page),
          onRetry: () => setState(() => _page = _load()),
          errorText: context.l10n.profileLoadError,
        ),
      ),
    ),
  );
}

/// Edits a draft of the profile; texts and look are sent on "Zapisz", pictures and pins at once.
class ProfileEditor extends ConsumerStatefulWidget {
  const ProfileEditor({super.key, required this.page});

  final ProfilePage page;

  @override
  ConsumerState<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends ConsumerState<ProfileEditor> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: _tabIcons.length, vsync: this)..addListener(_followTab);
  final _preview = ScrollController();
  late var _saved = widget.page.profile;
  late var _draft = widget.page.profile;
  late var _works = widget.page.works;
  var _saving = false;

  bool get _dirty => _draft != _saved;

  @override
  void dispose() {
    _tabs.dispose();
    _preview.dispose();
    super.dispose();
  }

  /// Gallery and section changes happen below the header: scroll the preview to where they show.
  void _followTab() {
    if (_tabs.indexIsChanging || !_preview.hasClients) return;
    final target = _tabs.index >= 3 ? _sectionsOffset : 0.0;
    _preview.animateTo(
      target.clamp(0, _preview.position.maxScrollExtent),
      duration: Motion.grow,
      curve: Curves.easeOutCubic,
    );
  }

  void _edit(ProfileOut profile) => setState(() => _draft = profile);

  void _editTheme(ProfileTheme theme) => _edit(_draft.copyWith(theme: theme));

  /// Pictures are saved on the server already: take them into both the saved copy and the draft.
  void _pictureSaved(ProfileOut fromServer) {
    setState(() {
      _saved = _saved.copyWith(avatarUrl: fromServer.avatarUrl, bannerUrl: fromServer.bannerUrl);
      _draft = _draft.copyWith(avatarUrl: fromServer.avatarUrl, bannerUrl: fromServer.bannerUrl);
    });
    _refreshProfile();
  }

  void _refreshProfile() {
    ref.invalidate(profileProvider(_saved.id));
    ref.invalidate(profileWorksProvider(_saved.id));
    ref.invalidate(meProvider);
  }

  void _toast(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    final t = context.l10n;
    setState(() => _saving = true);
    try {
      final saved = await ref.read(apiProvider).profiles.updateProfile(profileId: _draft.id, body: _updateOf(_draft));
      if (!mounted) return;
      setState(() => _saved = _draft = saved);
      _refreshProfile();
      ref.invalidate(feedProvider); // the home city may have changed
      _toast(t.profileSaved);
    } on DioException catch (e) {
      _toast(switch (e.response?.statusCode) {
        409 => t.profileUsernameTaken,
        422 => t.profileInvalidFields,
        _ => t.profileSaveError,
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editPinned() async {
    final t = context.l10n;
    final ids = await pickWorks(
      context,
      works: _works,
      initial: pinnedOf(_works).map((w) => w.id).toList(),
      title: t.profilePinnedWorks,
    );
    if (ids == null) return;
    try {
      await ref
          .read(apiProvider)
          .profiles
          .setPinnedArtworks(
            profileId: _draft.id,
            body: PinnedUpdate(artworkIds: ids),
          );
      setState(
        () => _works = [for (final w in _works) w.copyWith(pinOrder: ids.contains(w.id) ? ids.indexOf(w.id) : null)],
      );
      _refreshProfile();
    } on DioException {
      _toast(t.profilePinnedSaveError);
    }
  }

  Future<bool> _confirmLeave() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.profileLeaveTitle),
          content: Text(context.l10n.profileLeaveBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.profileLeaveStay)),
            TextButton(onPressed: () => Navigator.pop(context, true), child: Text(context.l10n.profileLeaveGo)),
          ],
        ),
      ) ??
      false;

  void _openFullPreview() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        body: Stack(
          children: [
            HeroMode(
              enabled: false,
              child: ProfileView(profile: _draft, works: _works, allowPlain: false),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(Space.s),
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: OnPhoto.scrim, shape: BoxShape.circle),
                  child: Builder(
                    builder: (context) => AppIconButton(
                      icon: Icons.close,
                      tooltip: context.l10n.profileClosePreview,
                      onPressed: () => Navigator.pop(context),
                      color: OnPhoto.light,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_dirty,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final navigator = Navigator.of(context);
      if (await _confirmLeave()) navigator.pop();
    },
    child: Column(
      children: [
        _TopBar(dirty: _dirty, saving: _saving, onClose: () => Navigator.maybePop(context), onSave: _save),
        Expanded(
          flex: 9,
          child: Stack(
            children: [
              Positioned.fill(
                child: EditPreview(profile: _draft, works: _works, controller: _preview),
              ),
              Positioned(
                right: Space.m,
                top: Space.l,
                child: Column(
                  spacing: Space.s,
                  children: [
                    _RoundAction(
                      icon: Icons.casino_outlined,
                      tooltip: context.l10n.profileRandomLook,
                      onTap: () => _editTheme(randomTheme(_draft.theme)),
                    ),
                    _RoundAction(icon: Icons.fullscreen_rounded, tooltip: context.l10n.profileFullPreview, onTap: _openFullPreview),
                    if (_dirty)
                      _RoundAction(icon: Icons.undo_rounded, tooltip: context.l10n.profileUndoChanges, onTap: () => _edit(_saved)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: context.colors.paper,
            border: Border(top: BorderSide(color: context.colors.ink)),
          ),
          child: TabBar(
            controller: _tabs,
            labelColor: context.colors.ink,
            unselectedLabelColor: context.colors.inkSoft,
            indicatorColor: context.colors.accent,
            indicatorWeight: 3,
            labelPadding: EdgeInsets.zero,
            labelStyle: context.display(12.5, weight: 600),
            unselectedLabelStyle: context.display(12.5, weight: 500),
            tabs: [
              for (final (i, label) in [
                context.l10n.profileTabText,
                context.l10n.profileTabStyle,
                context.l10n.profileTabShapes,
                context.l10n.profileTabGallery,
                context.l10n.profileTabSections,
              ].indexed)
                Tab(
                  height: textHeight(context, 58, 14),
                  icon: Icon(_tabIcons[i], size: 20),
                  text: label,
                  iconMargin: const EdgeInsets.only(bottom: 4),
                ),
            ],
          ),
        ),
        Expanded(
          flex: 11,
          child: ColoredBox(
            color: context.colors.paper,
            child: TabBarView(
              controller: _tabs,
              children: [
                EditTextTab(
                  profile: _draft,
                  onChanged: _edit,
                  onAvatarTap: () => changeAvatar(context, ref, _draft, onSaved: _pictureSaved, onError: _toast),
                  onBannerTap: () =>
                      changeBanner(context, ref, _draft, works: _works, onSaved: _pictureSaved, onError: _toast),
                ),
                EditStyleTab(theme: _draft.theme, onChanged: _editTheme),
                EditShapesTab(profile: _draft, sample: _works.firstOrNull, onChanged: _editTheme),
                EditGalleryTab(theme: _draft.theme, works: _works, onChanged: _editTheme, onEditPinned: _editPinned),
                EditSectionsTab(theme: _draft.theme, onChanged: _editTheme),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Body of PATCH /profiles/{id}; links get https:// when the artist left it out.
ProfileUpdate _updateOf(ProfileOut p) => ProfileUpdate(
  username: p.username,
  displayName: p.displayName.trim(),
  headline: p.headline ?? '',
  affiliation: p.affiliation ?? '',
  bio: p.bio ?? '',
  openForCommissions: p.openForCommissions,
  links: [for (final l in p.links) l.startsWith(RegExp('https?://')) ? l : 'https://$l'],
  theme: p.theme,
  homeCityId: p.homeCityId,
);

class _TopBar extends StatelessWidget {
  const _TopBar({required this.dirty, required this.saving, required this.onClose, required this.onSave});

  final bool dirty;
  final bool saving;
  final VoidCallback onClose;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.xs, Space.xs, Space.l, Space.xs),
    child: Row(
      children: [
        AppIconButton(icon: Icons.close, tooltip: context.l10n.commonClose, onPressed: onClose, color: context.colors.ink),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.profileYourProfile, style: context.display(20, weight: 700)),
              AnimatedSwitcher(
                duration: Motion.fade,
                child: Text(
                  dirty ? context.l10n.profileUnsaved : context.l10n.profileAllSaved,
                  key: ValueKey(dirty),
                  style: context.mono(11, color: dirty ? context.colors.accent : context.colors.inkSoft),
                ),
              ),
            ],
          ),
        ),
        AnimatedScale(
          scale: dirty ? 1 : 0.92,
          duration: Motion.fade,
          child: FilledButton.icon(
            onPressed: dirty && !saving ? onSave : null,
            style: FilledButton.styleFrom(backgroundColor: context.colors.accent, shape: const StadiumBorder()),
            icon: saving
                ? SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: context.colors.paper))
                : const Icon(Icons.check_rounded, size: 18),
            label: Text(context.l10n.commonSave, style: context.display(15, weight: 600).copyWith(color: context.colors.paper)),
          ),
        ),
      ],
    ),
  );
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.paper,
    shape: CircleBorder(side: BorderSide(color: context.colors.ink)),
    child: IconButton(
      icon: Icon(icon, color: context.colors.ink),
      tooltip: tooltip,
      onPressed: onTap,
    ),
  );
}
