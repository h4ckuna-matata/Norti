import 'package:artapp/app/app.dart';
import 'package:artapp/app/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home screen shows backend status', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [healthProvider.overrideWith((ref) async => 'ok')],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Backend: ok'), findsOneWidget);
  });
}
