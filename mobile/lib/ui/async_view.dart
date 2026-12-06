import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_button.dart';
import 'l10n.dart';
import 'tokens.dart';

/// Loading, empty and error states for an AsyncValue; data goes to [data].
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    required this.errorText,
    this.isEmpty,
    this.emptyText,
    this.keepDataOnReload = false,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final String errorText;
  final bool Function(T data)? isEmpty;
  final String? emptyText;

  /// Keeps showing the old data while a dependency reloads, instead of the spinner.
  final bool keepDataOnReload;

  @override
  Widget build(BuildContext context) => value.when(
    skipLoadingOnReload: keepDataOnReload,
    data: (d) => isEmpty?.call(d) ?? false ? Center(child: Text(emptyText ?? context.l10n.uiAsyncEmpty, style: context.mono(13))) : data(d),
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (_, _) => Center(child: AppButton(label: errorText, onPressed: onRetry, kind: AppButtonKind.quiet)),
  );
}
