import 'package:material_ui/material_ui.dart';

import 'palette.dart';

import 'tokens.dart';

enum AppButtonKind { primary, quiet }

/// primary: full-width black button. quiet: mono text link. Null onPressed disables it.
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.kind = AppButtonKind.primary});

  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;

  @override
  Widget build(BuildContext context) => switch (kind) {
    AppButtonKind.primary => ConstrainedBox(
      constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 50),
      child: FilledButton(
        onPressed: onPressed,
        child: Text(label, style: context.display(15, weight: 600).copyWith(color: context.colors.paper)),
      ),
    ),
    AppButtonKind.quiet => TextButton(onPressed: onPressed, child: Text(label, style: context.mono(13))),
  };
}
