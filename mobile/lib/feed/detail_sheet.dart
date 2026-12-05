import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'artwork_format.dart';

Future<void> showDetailSheet(BuildContext context, ArtworkOut work) => showAppSheet(context, DetailSheet(work: work));

/// Everything the API knows about one artwork.
class DetailSheet extends StatelessWidget {
  const DetailSheet({super.key, required this.work});

  final ArtworkOut work;

  @override
  Widget build(BuildContext context) {
    final rest = descriptionOf(work);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.s, Space.s, Space.xl),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.m, children: [
        Row(children: [
          Expanded(child: Text(titleOf(work), style: display(20, weight: 600))),
          AppIconButton(icon: Icons.close, tooltip: 'Zamknij', onPressed: () => Navigator.pop(context), color: ink),
        ]),
        Padding(
          padding: const EdgeInsets.only(right: Space.m),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 6, children: [
            InfoRow(label: 'autor', value: work.artist.displayName),
            InfoRow(label: 'wymiary', value: sizeLine(work)),
            InfoRow(label: 'cena', value: priceLine(work)),
            if (work.tags.isNotEmpty) InfoRow(label: 'tagi', value: tagsLine(work.tags)),
            if (rest.isNotEmpty) InfoRow(label: 'opis', value: rest),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(right: Space.m),
          child: AppButton(label: 'Napisz do autora', onPressed: () {
            final router = GoRouter.of(context);
            Navigator.pop(context);
            router.push(chatAboutWork(work));
          }),
        ),
      ]),
    );
  }
}
