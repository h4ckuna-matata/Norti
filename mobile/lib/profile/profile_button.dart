import 'package:material_ui/material_ui.dart';

import 'profile_style.dart';

/// Button in the profile's colors: filled with the accent, or outlined in the text color.
class ProfileButton extends StatelessWidget {
  const ProfileButton({
    super.key,
    required this.style,
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = true,
  });

  final ProfileStyle style;
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color = filled ? style.onAccent : style.text;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        if (icon != null) Icon(icon, size: 18, color: color),
        Flexible(child: Text(label, style: style.heading(15, color: color), textAlign: TextAlign.center)),
      ],
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(100));
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: filled
          ? FilledButton(
              style: FilledButton.styleFrom(backgroundColor: style.accent, shape: shape),
              onPressed: onPressed,
              child: child,
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: style.text),
                shape: shape,
              ),
              onPressed: onPressed,
              child: child,
            ),
    );
  }
}
