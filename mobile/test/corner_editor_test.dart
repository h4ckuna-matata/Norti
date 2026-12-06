import 'dart:io';

import 'package:artapp/upload/corner_editor.dart';
import 'package:artapp/upload/corners.dart';
import 'package:artapp/ui/theme.dart';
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
      theme: appLight,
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
    expect(confirmed![0].dx, confirmed![0].dx.roundToDouble());
    expect(confirmed![0].dy, corners[0].dy);
    expect(confirmed!.sublist(1), corners.sublist(1));
  });

  testWidgets('a loupe shows only while a corner is dragged', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final photo = (file: File('missing.jpg'), width: 1000, height: 1000, corners: insetCorners(1000, 1000));
    await tester.pumpWidget(MaterialApp(
      theme: appLight,
      home: Scaffold(body: CornerEditor(photo: photo, busy: false, onBack: () {}, onConfirm: (_) {})),
    ));

    final handle = tester.getCenter(find.byWidgetPredicate((w) => w is GestureDetector && w.onPanUpdate != null).first);
    expect(find.byType(ClipOval), findsNothing);
    final gesture = await tester.startGesture(handle);
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(find.byType(ClipOval), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(find.byType(ClipOval), findsNothing);
  });

  testWidgets('after the finger rests, the corner moves one photo pixel per 4 px', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Moves the first corner by 30 px, rests, then by [then] px more; returns that corner.
    Future<Offset> drag(double then) async {
      final photo = (file: File('missing.jpg'), width: 1000, height: 1000, corners: insetCorners(1000, 1000));
      List<Offset>? confirmed;
      await tester.pumpWidget(MaterialApp(
      theme: appLight,
        home: Scaffold(
          body: CornerEditor(key: UniqueKey(), photo: photo, busy: false, onBack: () {}, onConfirm: (c) => confirmed = c),
        ),
      ));
      final handle = tester.getCenter(find.byWidgetPredicate((w) => w is GestureDetector && w.onPanUpdate != null).first);
      final gesture = await tester.startGesture(handle);
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveBy(Offset(then, 0));
      await gesture.up();
      await tester.tap(find.text('Wyprostuj'));
      return confirmed![0];
    }

    final rested = await drag(0);
    final nudged = await drag(40);
    expect(nudged - rested, const Offset(10, 0));
  });
}
