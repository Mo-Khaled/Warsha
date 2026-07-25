import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';

void main() {
  Future<void> pumpColor(
    WidgetTester tester, {
    required Locale locale,
    required String? nameAr,
  }) => tester.pumpWidget(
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
            Text(localizeColor(context, 'Dark Green', nameAr)),
      ),
    ),
  );

  testWidgets('uses the API Arabic color name in Arabic locale', (
    tester,
  ) async {
    await pumpColor(tester, locale: const Locale('ar'), nameAr: 'أخضر داكن');

    expect(find.text('أخضر داكن'), findsOneWidget);
  });

  testWidgets('uses the English color name in English locale', (tester) async {
    await pumpColor(tester, locale: const Locale('en'), nameAr: 'أخضر داكن');

    expect(find.text('Dark Green'), findsOneWidget);
  });

  testWidgets(
    'uses the legacy Arabic map when older API data has no Arabic name',
    (tester) async {
      await pumpColor(tester, locale: const Locale('ar'), nameAr: null);

      expect(find.text('أخضر داكن'), findsOneWidget);
    },
  );
}
