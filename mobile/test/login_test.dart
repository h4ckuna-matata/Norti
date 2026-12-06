import 'package:artapp/auth/login_screen.dart';
import 'package:artapp/ui/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('validates credentials against the auth endpoint rules', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(theme: appLight, home: const LoginScreen())),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'bad-username');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.text('Use 3-30 letters, numbers, underscores, or periods.'),
      findsOneWidget,
    );

    await tester.enterText(fields.at(0), 'valid_name');
    await tester.enterText(fields.at(1), 'short');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.text('Use 3-30 letters, numbers, underscores, or periods.'),
      findsNothing,
    );
    expect(find.text('Password must be 8-128 characters.'), findsOneWidget);
  });

  testWidgets('switches between sign-in and account creation modes', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(theme: appLight, home: const LoginScreen())),
    );

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);

    await tester.tap(find.text('Already have an account? Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
