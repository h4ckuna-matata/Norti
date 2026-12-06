import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'tokens.dart';

// >------------------------------------------------------------------- Constants
const _dot = 5.0;
const _maxDots = 9;

/// A row of dots with the current one solid, read out as "2 z 5".
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.index, required this.color});

  final int count;
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.uiPageOf(index + 1, count),
    child: count > _maxDots
        ? Text('${index + 1}/$count', style: context.mono(11, color: color))
        : Row(mainAxisSize: MainAxisSize.min, children: [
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
