import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'corner_editor.dart';
import 'corners.dart';
import 'upload_form.dart';

/// Add an artwork: tips, then a photo, then its corners, then the form with the straightened scan.
class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  Photo? _photo;
  ScannedImage? _scan;
  var _busy = false;

  Future<void> _pick(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 2400);
    if (picked == null) return;
    final photo = await _run(preparePhotoInBackground(picked.path));
    if (photo != null) setState(() => _photo = photo);
  }

  Future<void> _straighten(List<Offset> corners) async {
    final photo = _photo!;
    final scan = await _run(straightenInBackground(photo, corners));
    if (scan == null) return;
    // Keep the adjusted corners, so going back from the form shows them again.
    setState(() {
      _photo = (file: photo.file, width: photo.width, height: photo.height, corners: corners);
      _scan = scan;
    });
  }

  // Waits for background image work with a spinner; on failure logs, shows a message and returns null.
  Future<T?> _run<T>(Future<T> work) async {
    setState(() => _busy = true);
    try {
      return await work;
    } catch (e, stack) {
      debugPrint('Photo processing failed: $e\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nie udało się wczytać zdjęcia.')));
      }
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo, scan = _scan;
    return Scaffold(
      body: SafeArea(
        child: scan != null
            ? UploadForm(
                scan: scan,
                onBack: () => setState(() => _scan = null),
                onRescan: () => setState(() {
                  _scan = null;
                  _photo = null;
                }),
              )
            : photo != null
            ? CornerEditor(
                photo: photo,
                busy: _busy,
                onBack: () => setState(() => _photo = null),
                onConfirm: _straighten,
              )
            : _Tips(busy: _busy, onPick: _pick),
      ),
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips({required this.busy, required this.onPick});

  final bool busy;
  final ValueChanged<ImageSource> onPick;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, Space.s, 28, 40),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.xl, children: [
      AppIconButton(icon: Icons.close, tooltip: 'Zamknij', onPressed: () => Navigator.pop(context)),
      const Spacer(),
      Text('Sfotografuj pracę', style: context.display(30, weight: 800)),
      Text(
        '1. Światło dzienne, bez lampy błyskowej.\n'
        '2. Połóż pracę na ciemnym, gładkim tle.\n'
        '3. Telefon równo nad pracą, cała praca w kadrze.',
        style: context.mono(12).copyWith(height: 1.6),
      ),
      Text(
        'Potem zaznaczysz rogi pracy, a aplikacja wyprostuje zdjęcie. Kolorów nie zmienia.',
        style: context.mono(11).copyWith(height: 1.5),
      ),
      if (busy)
        const Center(child: CircularProgressIndicator())
      else ...[
        AppButton(label: 'Zrób zdjęcie', onPressed: () => onPick(ImageSource.camera)),
        Center(
          child: AppButton(
            label: 'Wybierz z galerii',
            kind: AppButtonKind.quiet,
            onPressed: () => onPick(ImageSource.gallery),
          ),
        ),
      ],
    ]),
  );
}
