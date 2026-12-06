import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Round initial of a name.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: ink,
    child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: display(size * 0.42, weight: 600).copyWith(color: paper)),
  );
}
