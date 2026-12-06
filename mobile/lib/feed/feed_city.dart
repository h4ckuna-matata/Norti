import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'feed_provider.dart';

// >------------------------------------------------------------------- Constants
const _sheetHeightShare = 0.7;

/// Home city of the signed-in profile, or null when unset or not loaded yet.
CityOut? homeCity(WidgetRef ref) {
  final homeId = ref.watch(meProvider).value?.homeCityId;
  final cities = ref.watch(citiesProvider).value ?? const <CityOut>[];
  return cities.where((c) => c.id == homeId).firstOrNull;
}

/// Name of the city the feed is centered on: the picked one, else the home city, else null.
String? feedCityName(WidgetRef ref) => (ref.watch(feedCityProvider) ?? homeCity(ref))?.name;

/// Sheet with "my city" and every city. Out: true when the user picked one (the feed re-centers).
Future<bool> pickFeedCity(BuildContext context, WidgetRef ref) async {
  final picked = await showAppSheet<({CityOut? city})>(context, const _CitySheet());
  if (picked == null) return false;
  ref.read(feedCityProvider.notifier).set(picked.city);
  return true;
}

class _CitySheet extends ConsumerWidget {
  const _CitySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(feedCityProvider);
    final home = homeCity(ref);
    final cities = ref.watch(citiesProvider).value ?? const <CityOut>[];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * _sheetHeightShare,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.l, Space.xl, Space.xs),
            child: Text('Skąd pokazywać prace?', style: context.display(20, weight: 600)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.s),
            child: Text('Najpierw to miasto, potem coraz dalej.', style: context.mono(11)),
          ),
          _option(
            context,
            icon: Icons.home_outlined,
            label: 'Moje miasto',
            detail: home?.name ?? 'ustaw w edycji profilu',
            selected: current == null,
            city: null,
          ),
          Divider(color: context.colors.inkSoft, thickness: 0.5, height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: Space.s),
              children: [
                for (final c in cities)
                  _option(context, icon: Icons.place_outlined, label: c.name, selected: current?.id == c.id, city: c),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _option(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool selected,
    required CityOut? city,
    String? detail,
  }) {
    final color = selected ? context.colors.accent : context.colors.ink;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.xl),
      leading: Icon(icon, color: color),
      title: Text(label, style: context.display(16, weight: selected ? 700 : 500).copyWith(color: color)),
      subtitle: detail == null ? null : Text(detail, style: context.mono(11)),
      trailing: selected ? Icon(Icons.check, color: context.colors.accent) : null,
      onTap: () => Navigator.pop(context, (city: city)),
    );
  }
}
