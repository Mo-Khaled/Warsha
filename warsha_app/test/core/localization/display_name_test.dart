import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warsha_app/core/localization/display_name.dart';

void main() {
  Future<void> pumpName(WidgetTester tester, {required Locale locale}) {
    return tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) =>
              Text(displayName(context, 'Ahmed Karim', 'احمد كريم')),
        ),
      ),
    );
  }

  testWidgets('shows the saved Arabic profile name in Arabic mode', (
    tester,
  ) async {
    await pumpName(tester, locale: const Locale('ar'));

    expect(find.text('احمد كريم'), findsOneWidget);
    expect(find.text('Ahmed Karim'), findsNothing);
  });

  testWidgets('keeps the original profile name in English mode', (
    tester,
  ) async {
    await pumpName(tester, locale: const Locale('en'));

    expect(find.text('Ahmed Karim'), findsOneWidget);
    expect(find.text('احمد كريم'), findsNothing);
  });
}
