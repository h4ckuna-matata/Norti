import 'dart:io';

import 'package:artapp/upload/corner_editor.dart';
import 'package:artapp/upload/corners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('dragging next to a handle moves that corner, Wyprostuj returns the corners', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final corners = insetCorners(1000, 1000);
    final photo = (file: File('missing.jpg'), width: 1000, height: 1000, corners: corners);
    List<Offset>? confirmed;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CornerEditor(photo: photo, busy: false, onBack: () {}, onConfirm: (c) => confirmed = c),
      ),
    ));

    final handles = find.byWidgetPredicate((w) => w is GestureDetector && w.onPanUpdate != null);
    expect(handles, findsNWidgets(4));
    final handle = tester.getCenter(handles.first);
    await tester.dragFrom(handle + const Offset(16, 16), const Offset(60, 0));
    await tester.tap(find.text('Wyprostuj'));

    expect(confirmed![0].dx, greaterThan(corners[0].dx + 60));
    expect(confirmed![0].dy, corners[0].dy);
    expect(confirmed!.sublist(1), corners.sublist(1));
  });
}
