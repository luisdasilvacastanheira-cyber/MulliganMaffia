import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golfgroep/core/l10n/app_strings.dart';
import 'package:golfgroep/features/auth/presentation/screens/login_screen.dart';

void main() {
  testWidgets('LoginScreen toont velden en valideert lege invoer',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: LoginScreen()),
      ),
    );

    // Twee invoervelden (e-mail + wachtwoord).
    expect(find.byType(TextFormField), findsNWidgets(2));
    // Inlog-knop aanwezig.
    expect(find.widgetWithText(FilledButton, AppStrings.login), findsOneWidget);

    // Tik op inloggen met lege velden -> validatiemeldingen verschijnen.
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.login));
    await tester.pump();

    expect(find.text(AppStrings.enterEmail), findsOneWidget);
    expect(find.text(AppStrings.enterPassword), findsOneWidget);
  });
}
