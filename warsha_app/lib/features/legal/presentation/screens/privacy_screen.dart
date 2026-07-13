import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return DarkScaffold(
      title: l10n.privacyPolicy,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.lastUpdated}: 2026-06-27',
                style: TextStyle(fontSize: 12, color: context.appColors.textTertiary),
              ),
              const SizedBox(height: 20),
              ...(isArabic ? _arabicPrivacy(context) : _englishPrivacy(context)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _englishPrivacy(BuildContext context) {
    return [
      _section(context, '1. Data Collection',
          'We collect the following information when you use Warsha:\n'
          '• Account information: name, email, phone number, profile photo\n'
          '• Vehicle data: make, model, year, plate number, mileage, color\n'
          '• Location data: GPS coordinates for nearby workshop search\n'
          '• Booking history: service records, dates, workshop interactions\n'
          '• AI conversation data: questions and responses about your vehicles\n'
          '• Device information: device type, OS version, app version'),
      _section(context, '2. How We Use Your Data',
          'We use your information to:\n'
          '• Provide and improve the Warsha platform services\n'
          '• Connect you with workshops and manage bookings\n'
          '• Provide AI-powered vehicle advice\n'
          '• Send booking confirmations, reminders, and notifications\n'
          '• Process subscription payments through secure gateways\n'
          '• Analyze usage patterns to improve the app experience\n'
          '• Ensure platform security and prevent fraud'),
      _section(context, '3. Data Sharing',
          'We share your data only in these circumstances:\n'
          '• With workshops: your name and vehicle info when you book a service\n'
          '• With payment processors: Stripe, Paymob, or Fawry for transactions\n'
          '• With AI service providers: anonymized vehicle questions for AI responses\n'
          '• Legal requirements: when required by Egyptian law or court order\n\n'
          'We never sell your personal data to advertisers or data brokers.'),
      _section(context, '4. Data Security',
          'We implement industry-standard security measures:\n'
          '• All data transmitted over HTTPS (TLS encryption)\n'
          '• Passwords are hashed using BCrypt (never stored in plaintext)\n'
          '• JWT tokens for secure authentication with automatic expiration\n'
          '• Secure token storage on device (Keychain/EncryptedSharedPreferences)\n'
          '• Database hosted on secured cloud infrastructure\n'
          '• Redis caching with encrypted connections\n'
          '• Regular security audits and vulnerability assessments'),
      _section(context, '5. Data Retention',
          '• Active accounts: data retained while account is active\n'
          '• Deleted accounts: data purged within 30 days of account deletion\n'
          '• Booking records: retained for 2 years for service history\n'
          '• AI conversations: deleted upon user request or account deletion\n'
          '• Payment records: retained as required by financial regulations'),
      _section(context, '6. Your Rights',
          'Under applicable data protection laws, you have the right to:\n'
          '• Access: request a copy of your personal data\n'
          '• Correction: update inaccurate information via app settings\n'
          '• Deletion: delete your account and associated data\n'
          '• Portability: request your data in a machine-readable format\n'
          '• Withdrawal: revoke consent for optional data processing\n'
          '• Objection: object to data processing for marketing purposes'),
      _section(context, '7. Location Data',
          'We collect location data only when:\n'
          '• You explicitly search for nearby workshops\n'
          '• A workshop owner sets their workshop location\n\n'
          'Location data is not collected in the background. You can revoke location permission at any time through your device settings.'),
      _section(context, '8. Children\'s Privacy',
          'Warsha is not intended for users under 18 years of age. We do not knowingly collect data from minors. If we discover that a minor has created an account, we will promptly delete it.'),
      _section(context, '9. Third-Party Services',
          'Warsha integrates with third-party services that have their own privacy policies:\n'
          '• Stripe (stripe.com/privacy) - payment processing\n'
          '• Paymob (paymob.com/privacy) - payment processing\n'
          '• Fawry (fawry.com/privacy) - payment processing\n'
          '• Google Maps - location and mapping services'),
      _section(context, '10. Updates to This Policy',
          'We may update this Privacy Policy from time to time. We will notify you of significant changes through the app or via email. Continued use of Warsha after changes constitutes acceptance of the updated policy.'),
      _section(context, '11. Contact Us',
          'For privacy-related questions or to exercise your rights:\n'
          'Email: privacy@warsha.app\n'
          'Address: Cairo, Egypt\n\n'
          'Data Protection Officer: dpo@warsha.app'),
    ];
  }

  List<Widget> _arabicPrivacy(BuildContext context) {
    return [
      _section(context, '١. جمع البيانات',
          'نجمع المعلومات التالية عند استخدامك لورشة:\n'
          '• معلومات الحساب: الاسم، البريد الإلكتروني، رقم الهاتف، صورة الملف الشخصي\n'
          '• بيانات المركبة: الماركة، الموديل، السنة، رقم اللوحة، المسافة المقطوعة، اللون\n'
          '• بيانات الموقع: إحداثيات GPS للبحث عن الورش القريبة\n'
          '• سجل الحجوزات: سجلات الخدمة والتواريخ والتفاعلات مع الورش\n'
          '• بيانات محادثات الذكاء الاصطناعي: الأسئلة والإجابات حول مركباتك\n'
          '• معلومات الجهاز: نوع الجهاز، إصدار نظام التشغيل، إصدار التطبيق'),
      _section(context, '٢. كيف نستخدم بياناتك',
          'نستخدم معلوماتك لـ:\n'
          '• تقديم وتحسين خدمات منصة ورشة\n'
          '• ربطك بالورش وإدارة الحجوزات\n'
          '• تقديم نصائح مركبات مدعومة بالذكاء الاصطناعي\n'
          '• إرسال تأكيدات الحجز والتذكيرات والإشعارات\n'
          '• معالجة مدفوعات الاشتراك عبر بوابات دفع آمنة\n'
          '• تحليل أنماط الاستخدام لتحسين تجربة التطبيق\n'
          '• ضمان أمان المنصة ومنع الاحتيال'),
      _section(context, '٣. مشاركة البيانات',
          'نشارك بياناتك فقط في هذه الحالات:\n'
          '• مع الورش: اسمك ومعلومات مركبتك عند حجز خدمة\n'
          '• مع معالجي الدفع: Stripe أو Paymob أو Fawry للمعاملات\n'
          '• مع مزودي خدمة الذكاء الاصطناعي: أسئلة مجهولة الهوية للحصول على ردود\n'
          '• المتطلبات القانونية: عندما يتطلب القانون المصري أو أمر المحكمة ذلك\n\n'
          'لا نبيع بياناتك الشخصية أبداً للمعلنين أو وسطاء البيانات.'),
      _section(context, '٤. أمان البيانات',
          'نطبق إجراءات أمان معيارية:\n'
          '• جميع البيانات تُنقل عبر HTTPS (تشفير TLS)\n'
          '• كلمات المرور مُشفرة باستخدام BCrypt (لا تُخزن أبداً كنص عادي)\n'
          '• رموز JWT للمصادقة الآمنة مع انتهاء صلاحية تلقائي\n'
          '• تخزين آمن للرموز على الجهاز\n'
          '• قاعدة البيانات مستضافة على بنية تحتية سحابية آمنة\n'
          '• تدقيقات أمنية منتظمة وتقييمات للثغرات'),
      _section(context, '٥. الاحتفاظ بالبيانات',
          '• الحسابات النشطة: تُحفظ البيانات طالما الحساب نشط\n'
          '• الحسابات المحذوفة: تُحذف البيانات خلال ٣٠ يوماً من حذف الحساب\n'
          '• سجلات الحجز: تُحفظ لمدة سنتين لسجل الخدمة\n'
          '• محادثات الذكاء الاصطناعي: تُحذف عند طلب المستخدم أو حذف الحساب\n'
          '• سجلات الدفع: تُحفظ وفقاً للوائح المالية'),
      _section(context, '٦. حقوقك',
          'بموجب قوانين حماية البيانات المعمول بها، لديك الحق في:\n'
          '• الوصول: طلب نسخة من بياناتك الشخصية\n'
          '• التصحيح: تحديث المعلومات غير الدقيقة عبر إعدادات التطبيق\n'
          '• الحذف: حذف حسابك والبيانات المرتبطة\n'
          '• النقل: طلب بياناتك بتنسيق قابل للقراءة آلياً\n'
          '• السحب: سحب الموافقة على المعالجة الاختيارية\n'
          '• الاعتراض: الاعتراض على معالجة البيانات لأغراض تسويقية'),
      _section(context, '٧. بيانات الموقع',
          'نجمع بيانات الموقع فقط عندما:\n'
          '• تبحث صراحة عن ورش قريبة\n'
          '• يحدد صاحب ورشة موقع ورشته\n\n'
          'لا تُجمع بيانات الموقع في الخلفية. يمكنك إلغاء إذن الموقع في أي وقت من إعدادات جهازك.'),
      _section(context, '٨. خصوصية الأطفال',
          'ورشة غير مخصصة للمستخدمين تحت ١٨ عاماً. لا نجمع بيانات من القاصرين عمداً. إذا اكتشفنا أن قاصراً أنشأ حساباً، سنحذفه فوراً.'),
      _section(context, '٩. خدمات الطرف الثالث',
          'تتكامل ورشة مع خدمات طرف ثالث لها سياسات خصوصية خاصة:\n'
          '• Stripe - معالجة المدفوعات\n'
          '• Paymob - معالجة المدفوعات\n'
          '• Fawry - معالجة المدفوعات\n'
          '• خرائط جوجل - خدمات الموقع والخرائط'),
      _section(context, '١٠. تحديثات هذه السياسة',
          'قد نحدث سياسة الخصوصية هذه من وقت لآخر. سنُخطرك بالتغييرات المهمة عبر التطبيق أو البريد الإلكتروني. يُعتبر الاستمرار في استخدام ورشة بعد التغييرات قبولاً للسياسة المحدثة.'),
      _section(context, '١١. تواصل معنا',
          'لأسئلة الخصوصية أو لممارسة حقوقك:\n'
          'البريد الإلكتروني: privacy@warsha.app\n'
          'العنوان: القاهرة، مصر\n\n'
          'مسؤول حماية البيانات: dpo@warsha.app'),
    ];
  }

  Widget _section(BuildContext context, String title, String body) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: context.appColors.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              fontSize: 13,
              color: context.appColors.textMuted,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}
