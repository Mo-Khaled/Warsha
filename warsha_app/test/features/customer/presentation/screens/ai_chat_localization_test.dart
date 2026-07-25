import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warsha_app/core/theme/app_theme.dart';
import 'package:warsha_app/features/ai/data/models/ai_models.dart';
import 'package:warsha_app/features/customer/presentation/screens/ai_chat_screen.dart';
import 'package:warsha_app/generated/app_localizations.dart';

void main() {
  Future<void> pumpChatLabels(
    WidgetTester tester, {
    required Locale locale,
    required int remaining,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: S.supportedLocales,
        localizationsDelegates: S.localizationsDelegates,
        theme: AppTheme.light(locale: locale.languageCode),
        home: Scaffold(
          body: Column(
            children: [
              AiQuotaText(remaining: remaining),
              const AiThinkingStatusText(),
              AiChatMessageBubble(
                showTimestamp: false,
                message: AiMessageModel(
                  id: 'answer',
                  role: 'ASSISTANT',
                  message: 'Verified answer',
                  createdAt: DateTime.utc(2026),
                  sources: const [
                    AiSourceModel(
                      title: 'BYD',
                      url: 'https://www.byd.com/example',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('Arabic chat chrome localizes quota, thinking, and sources', (
    tester,
  ) async {
    await pumpChatLabels(tester, locale: const Locale('ar'), remaining: 4);

    expect(find.text('٤ رسائل متبقية'), findsOneWidget);
    expect(find.text('أراجع المعلومات الأساسية…'), findsOneWidget);
    expect(find.text('المصادر'), findsOneWidget);
    expect(find.text('BYD'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('أبسطها لك في خطوات…'), findsOneWidget);
  });

  testWidgets('English chat chrome shows a complete remaining quota', (
    tester,
  ) async {
    await pumpChatLabels(tester, locale: const Locale('en'), remaining: 5);

    expect(find.text('5 messages remaining'), findsOneWidget);
    expect(find.text('Checking the basics…'), findsOneWidget);
    expect(find.text('Sources'), findsOneWidget);
  });

  testWidgets('Unlimited plans retain the unlimited label', (
    tester,
  ) async {
    await pumpChatLabels(
      tester,
      locale: const Locale('en'),
      remaining: 2147483647,
    );

    expect(find.text('Unlimited'), findsOneWidget);
    expect(find.text('Checking the basics…'), findsOneWidget);
    expect(find.text('Sources'), findsOneWidget);
  });

  test('AI models parse bilingual vehicle labels and persisted sources', () {
    final conversation = AiConversationModel.fromJson({
      'id': 'conversation',
      'vehicleInfo': 'BYD Leopard 7 2026',
      'vehicleInfoAr': 'بي واي دي ليوبارد ٧ 2026',
      'messages': [
        {
          'id': 'answer',
          'role': 'ASSISTANT',
          'message': 'Answer',
          'createdAt': '2026-07-25T00:00:00.000Z',
          'sources': [
            {'title': 'BYD', 'url': 'https://www.byd.com/example'},
          ],
        },
      ],
    });

    expect(conversation.vehicleInfoAr, contains('بي واي دي'));
    expect(conversation.messages.single.sources.single.title, 'BYD');
  });
}
