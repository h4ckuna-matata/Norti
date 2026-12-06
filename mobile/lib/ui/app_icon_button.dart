import 'package:material_ui/material_ui.dart';

/// Icon button with a required tooltip, which screen readers read out. Null color means the theme's ink.
class AppIconButton extends StatelessWidget {
  const AppIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed, this.color});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      IconButton(onPressed: onPressed, tooltip: tooltip, icon: Icon(icon, color: color));
}
