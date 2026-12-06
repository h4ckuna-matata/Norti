import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../feed/feed_provider.dart';
import '../ui/ui.dart';
import 'corners.dart';
import 'upload_artwork.dart';

/// Form for a scanned artwork; publishes it and goes back to the feed.
class UploadForm extends ConsumerStatefulWidget {
  const UploadForm({super.key, required this.scan, required this.onBack, required this.onRescan});

  final ScannedImage scan;
  final VoidCallback onBack;
  final VoidCallback onRescan;

  @override
  ConsumerState<UploadForm> createState() => _UploadFormState();
}

class _UploadFormState extends ConsumerState<UploadForm> {
  final _description = TextEditingController();
  final _width = TextEditingController();
  final _height = TextEditingController();
  final _price = TextEditingController();
  var _heightFromScan = true;
  var _selling = true;
  int? _cityId;
  var _sending = false;
  var _failed = false;

  @override
  void dispose() {
    for (final c in [_description, _width, _height, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  // Typing the width fills the height from the scan's proportions until the user edits the height.
  void _onWidth(String value) {
    final width = parseCm(value);
    if (!_heightFromScan || width == null) return;
    final height = width * widget.scan.height / widget.scan.width;
    setState(() => _height.text = formatCm(height, Localizations.localeOf(context).toString()));
  }

  Future<void> _publish(int cityId) async {
    final width = parseCm(_width.text), height = parseCm(_height.text);
    if (width == null || height == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.uploadSizeMissing)));
      return;
    }
    final body = ArtworkCreate(
      cityId: cityId,
      description: _description.text.trim(),
      widthCm: width,
      heightCm: height,
      price: _selling ? int.tryParse(_price.text.trim()) : null,
      status: _selling ? ArtworkStatus.available : ArtworkStatus.notForSale,
    );
    setState(() => _sending = true);
    try {
      await uploadArtwork(ref.read(apiProvider), body, widget.scan.file);
      ref.invalidate(feedProvider);
      if (mounted) context.go('/');
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cities = ref.watch(citiesProvider).value ?? const <CityOut>[];
    final cityId = _cityId ?? ref.watch(meProvider).value?.homeCityId ?? (cities.isEmpty ? null : cities.first.id);
    return PopScope(
      canPop: !_sending,
      child: Stack(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _topBar(),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(24, 0, 24, Space.l), children: [
              _preview(),
              const SizedBox(height: Space.l),
              _fields(cities, cityId),
            ]),
          ),
          if (_failed)
            Container(
              margin: const EdgeInsets.fromLTRB(24, 0, 24, Space.m),
              padding: const EdgeInsets.all(Space.m),
              color: context.colors.ink,
              child: Text(context.l10n.uploadSendFailed, style: context.mono(12, color: context.colors.paper)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: AppButton(
              label: _failed ? context.l10n.commonRetry : context.l10n.uploadPublish,
              onPressed: _sending || cityId == null ? null : () => _publish(cityId),
            ),
          ),
        ]),
        if (_sending) const _SendingOverlay(),
      ]),
    );
  }

  Widget _topBar() => Row(children: [
    AppIconButton(icon: Icons.arrow_back, tooltip: context.l10n.commonBack, onPressed: _sending ? null : widget.onBack),
    Expanded(child: Text(context.l10n.uploadNewArtwork, style: context.mono(12), textAlign: TextAlign.center)),
    AppButton(label: context.l10n.uploadRescan, kind: AppButtonKind.quiet, onPressed: _sending ? null : widget.onRescan),
  ]);

  Widget _preview() => Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.xs, children: [
    Container(
      height: 236,
      color: const Color(0xFF2B2622),
      padding: const EdgeInsets.all(Space.m),
      child: Image.file(widget.scan.file, fit: BoxFit.contain, cacheHeight: 600),
    ),
    Text('${widget.scan.width} × ${widget.scan.height} px', style: context.mono(10)),
  ]);

  Widget _fields(List<CityOut> cities, int? cityId) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Space.l,
    children: [
      TextField(
        controller: _description,
        minLines: 2,
        maxLines: 5,
        decoration: _label(context.l10n.uploadDescriptionLabel),
      ),
      Row(spacing: Space.m, children: [
        Expanded(child: _number(_width, context.l10n.uploadWidthLabel, onChanged: _onWidth)),
        Expanded(
          child: _number(_height, context.l10n.uploadHeightLabel, onChanged: (_) => setState(() => _heightFromScan = false)),
        ),
      ]),
      if (_heightFromScan && _height.text.isNotEmpty)
        Text(context.l10n.uploadHeightFromScan, style: context.mono(10, color: context.colors.accent)),
      Row(spacing: Space.s, children: [
        _choice(context.l10n.uploadForSale, _selling, () => setState(() => _selling = true)),
        _choice(context.l10n.uploadJustShowing, !_selling, () => setState(() => _selling = false)),
      ]),
      if (_selling) _number(_price, context.l10n.uploadPriceLabel, decimal: false),
      DropdownButtonFormField<int>(
        initialValue: cityId,
        decoration: _label(context.l10n.uploadCityLabel),
        items: [for (final c in cities) DropdownMenuItem(value: c.id, child: Text(c.name))],
        onChanged: (id) => setState(() => _cityId = id),
      ),
    ],
  );

  Widget _number(TextEditingController c, String label, {ValueChanged<String>? onChanged, bool decimal = true}) =>
      TextField(
        controller: c,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        style: context.display(18),
        decoration: _label(label),
        onChanged: onChanged,
      );

  Widget _choice(String label, bool selected, VoidCallback onTap) => ChoiceChip(
    label: Text(label, style: context.mono(12, color: selected ? context.colors.paper : context.colors.ink)),
    selected: selected,
    onSelected: (_) => onTap(),
    showCheckmark: false,
    selectedColor: context.colors.ink,
    backgroundColor: context.colors.paper,
    shape: RoundedRectangleBorder(side: BorderSide(color: context.colors.ink)),
  );

  InputDecoration _label(String text) => InputDecoration(labelText: text, labelStyle: context.mono(11));
}

class _SendingOverlay extends StatelessWidget {
  const _SendingOverlay();

  @override
  Widget build(BuildContext context) => Container(
    color: OnPhoto.scrim,
    alignment: Alignment.center,
    child: Container(
      width: 270,
      padding: const EdgeInsets.all(22),
      color: context.colors.paper,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.m, children: [
        Text(context.l10n.uploadSending, style: context.display(18, weight: 600)),
        LinearProgressIndicator(color: context.colors.accent),
      ]),
    ),
  );
}

/// In: "35", "35,5" or "35.5". Out: a positive number of cm, or null.
double? parseCm(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value > 0 ? value : null;
}

/// In: 50.04 and a locale like "pl". Out: "50" or "50,4" (one decimal, the locale's separator).
String formatCm(double cm, String locale) => NumberFormat('0.#', locale).format(cm);
