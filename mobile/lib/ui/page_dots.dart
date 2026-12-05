import 'package:material_ui/material_ui.dart';

// >------------------------------------------------------------------- Constants
const _dot = 5.0;

/// A row of dots with the current one solid, read out as "2 z 5".
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.index, required this.color});

  final int count;
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${index + 1} z $count',
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < count; i++)
        Container(
          width: _dot,
          height: _dot,
          margin: const EdgeInsets.only(left: _dot),
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: i == index ? 1 : 0.25)),
        ),
    ]),
  );
}
