import 'package:artapp/auth/login_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('validates credentials against the auth endpoint rules', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: polishApp(home: const LoginScreen())),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'bad-username');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.text('Zaloguj się'));
    await tester.pumpAndSettle();
    expect(
      find.text('Użyj 3–30 liter, cyfr, podkreśleń lub kropek.'),
      findsOneWidget,
    );

    await tester.enterText(fields.at(0), 'valid_name');
    await tester.enterText(fields.at(1), 'short');
    await tester.tap(find.text('Zaloguj się'));
    await tester.pumpAndSettle();
    expect(
      find.text('Użyj 3–30 liter, cyfr, podkreśleń lub kropek.'),
      findsNothing,
    );
    expect(find.text('Hasło musi mieć od 8 do 128 znaków.'), findsOneWidget);
  });

  testWidgets('switches between sign-in and account creation modes', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: polishApp(home: const LoginScreen())),
    );

    await tester.tap(find.text('Nie masz konta? Załóż je'));
    await tester.pumpAndSettle();
    expect(find.text('Załóż konto'), findsNWidgets(2)); // title and button share the text in Polish

    await tester.tap(find.text('Masz już konto? Zaloguj się'));
    await tester.pumpAndSettle();
    expect(find.text('Witaj ponownie'), findsOneWidget);
    expect(find.text('Zaloguj się'), findsOneWidget);
  });
}
