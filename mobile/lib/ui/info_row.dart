import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

// >------------------------------------------------------------------- Constants
const _labelWidth = 96.0;

/// A small mono label on the left, the value on the right.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    SizedBox(
      width: _labelWidth,
      child: Padding(padding: const EdgeInsets.only(top: 2), child: Text(label, style: context.mono(11))),
    ),
    Expanded(child: Text(value, style: context.display(14))),
  ]);
}
