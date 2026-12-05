import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../core/api/generated/api.dart';
import 'artwork_format.dart';

Future<void> showDetailSheet(BuildContext context, ArtworkOut work) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  barrierColor: Colors.transparent,
  builder: (_) => DetailSheet(work: work),
);

/// Everything the API knows about one artwork.
class DetailSheet extends StatelessWidget {
  const DetailSheet({super.key, required this.work});

  final ArtworkOut work;

  @override
  Widget build(BuildContext context) {
    final rest = work.description.split('\n').skip(1).join('\n').trim();
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: ink))),
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: [
          Row(children: [
            Expanded(child: Text(titleOf(work), style: display(20, weight: 600))),
            IconButton(onPressed: () => Navigator.pop(context), tooltip: 'Zamknij', icon: const Icon(Icons.close, color: ink)),
          ]),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 6, children: [
              _row('autor', work.artist.displayName),
              _row('wymiary', sizeLine(work)),
              _row('cena', priceLine(work)),
              if (work.tags.isNotEmpty) _row('tagi', work.tags.map((t) => '#$t').join(' ')),
              if (rest.isNotEmpty) _row('opis', rest),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () {}, // Chat comes later.
                style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: paper, shape: const RoundedRectangleBorder()),
                child: Text('Napisz do autora', style: display(15, weight: 600).copyWith(color: paper)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _row(String label, String value) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    SizedBox(width: 96, child: Padding(padding: const EdgeInsets.only(top: 2), child: Text(label, style: mono(11)))),
    Expanded(child: Text(value, style: display(14))),
  ]);
}
