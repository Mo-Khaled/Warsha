import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return DarkScaffold(
      title: l10n.termsAndConditions,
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
              ...(isArabic ? _arabicTerms(context) : _englishTerms(context)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _englishTerms(BuildContext context) {
    return [
      _section(context, '1. Introduction',
          'Welcome to Warsha ("the App"). By using Warsha, you agree to these Terms and Conditions. Warsha is a car workshop and maintenance platform that connects vehicle owners with auto repair workshops. These terms govern your use of the App, whether as a Customer, Workshop Owner, or Administrator.'),
      _section(context, '2. User Accounts',
          'You must register an account to use Warsha. You are responsible for maintaining the confidentiality of your account credentials. You must provide accurate and complete information during registration. Each user may only maintain one account. We reserve the right to suspend or terminate accounts that violate these terms.'),
      _section(context, '3. Customer Terms',
          'As a Customer, you may search for workshops, book services, manage vehicles, and leave reviews. All bookings are subject to workshop availability and confirmation. You agree to arrive at the scheduled time or cancel at least 24 hours in advance. Reviews must be honest, relevant, and based on actual service experiences.'),
      _section(context, '4. Workshop Owner Terms',
          'As a Workshop Owner, you must provide accurate information about your workshop, including services offered, working hours, and location. You agree to honor confirmed bookings. Workshop listings are subject to admin approval. You must maintain professional standards and respond to customer inquiries promptly.'),
      _section(context, '5. Booking Policy',
          'Bookings are created through the App and require workshop confirmation. Customers may cancel pending bookings at any time. Confirmed bookings should be cancelled at least 24 hours before the scheduled time. Workshops may reject booking requests with valid reasons. Completed jobs may be reviewed by customers.'),
      _section(context, '6. Payment Terms',
          'Warsha offers subscription plans with different feature tiers (Free, Basic, Premium). Subscription fees are billed monthly through supported payment gateways (Stripe, Paymob, Fawry). Subscriptions auto-renew unless cancelled. Refunds are handled according to the payment gateway policies. Workshop service payments are handled directly between customers and workshops.'),
      _section(context, '7. AI Assistant',
          'The AI Assistant provides vehicle-related advice based on the information you provide. AI responses are for informational purposes only and should not replace professional mechanical diagnosis. Daily message limits apply based on your subscription tier. We do not guarantee the accuracy of AI-generated advice.'),
      _section(context, '8. Content & Reviews',
          'Users retain ownership of content they create (reviews, photos, descriptions). By posting content, you grant Warsha a non-exclusive license to display it within the App. Reviews must not contain defamatory, offensive, or misleading content. We reserve the right to moderate and remove inappropriate content.'),
      _section(context, '9. Privacy & Data',
          'Your use of Warsha is also governed by our Privacy Policy. We collect location data to provide nearby workshop features. Vehicle information is stored securely and used only for service purposes. We do not sell personal data to third parties.'),
      _section(context, '10. Limitation of Liability',
          'Warsha acts as a platform connecting customers and workshops. We are not responsible for the quality of workshop services. We are not liable for disputes between customers and workshops. Our liability is limited to the subscription fees paid in the preceding 12 months.'),
      _section(context, '11. Termination',
          'You may delete your account at any time through the App settings. We may suspend or terminate accounts that violate these terms. Upon termination, your data will be retained for 30 days before permanent deletion. Active subscriptions will not be refunded upon voluntary termination.'),
      _section(context, '12. Governing Law',
          'These terms are governed by the laws of the Arab Republic of Egypt. Any disputes shall be resolved through the competent courts in Cairo, Egypt. These terms may be updated from time to time. Continued use of the App constitutes acceptance of updated terms.'),
      _section(context, '13. Contact',
          'For questions about these terms, contact us at:\nEmail: support@warsha.app\nAddress: Cairo, Egypt'),
    ];
  }

  List<Widget> _arabicTerms(BuildContext context) {
    return [
      _section(context, '١. المقدمة',
          'مرحباً بك في ورشة ("التطبيق"). باستخدامك لتطبيق ورشة، فإنك توافق على هذه الشروط والأحكام. ورشة هي منصة لصيانة السيارات تربط أصحاب المركبات بورش الإصلاح. تحكم هذه الشروط استخدامك للتطبيق سواء كنت عميلاً أو صاحب ورشة أو مديراً.'),
      _section(context, '٢. حسابات المستخدمين',
          'يجب عليك التسجيل لاستخدام ورشة. أنت مسؤول عن الحفاظ على سرية بيانات حسابك. يجب تقديم معلومات دقيقة وكاملة عند التسجيل. يحق لكل مستخدم امتلاك حساب واحد فقط. نحتفظ بالحق في تعليق أو إنهاء الحسابات المخالفة.'),
      _section(context, '٣. شروط العملاء',
          'بصفتك عميلاً، يمكنك البحث عن ورش والحجز وإدارة مركباتك وكتابة التقييمات. جميع الحجوزات خاضعة لتوفر الورشة وتأكيدها. توافق على الحضور في الموعد المحدد أو الإلغاء قبل ٢٤ ساعة على الأقل. يجب أن تكون التقييمات صادقة ومبنية على تجارب فعلية.'),
      _section(context, '٤. شروط أصحاب الورش',
          'بصفتك صاحب ورشة، يجب تقديم معلومات دقيقة عن ورشتك بما في ذلك الخدمات وساعات العمل والموقع. توافق على الالتزام بالحجوزات المؤكدة. قوائم الورش خاضعة لموافقة الإدارة. يجب الحفاظ على معايير مهنية والرد على استفسارات العملاء بسرعة.'),
      _section(context, '٥. سياسة الحجز',
          'يتم إنشاء الحجوزات من خلال التطبيق وتتطلب تأكيد الورشة. يمكن للعملاء إلغاء الحجوزات المعلقة في أي وقت. يجب إلغاء الحجوزات المؤكدة قبل ٢٤ ساعة من الموعد. يمكن للورش رفض طلبات الحجز لأسباب مشروعة. يمكن للعملاء تقييم الأعمال المكتملة.'),
      _section(context, '٦. شروط الدفع',
          'تقدم ورشة خطط اشتراك بمستويات مختلفة (مجاني، أساسي، متميز). رسوم الاشتراك تُحصّل شهرياً عبر بوابات الدفع المدعومة. تتجدد الاشتراكات تلقائياً ما لم يتم إلغاؤها. تُعالج المبالغ المستردة وفقاً لسياسات بوابة الدفع. مدفوعات خدمات الورشة تتم مباشرة بين العملاء والورش.'),
      _section(context, '٧. مساعد الذكاء الاصطناعي',
          'يقدم مساعد الذكاء الاصطناعي نصائح متعلقة بالمركبات بناءً على المعلومات المقدمة. ردود الذكاء الاصطناعي لأغراض إعلامية فقط ولا تغني عن التشخيص المهني. تُطبق حدود الرسائل اليومية حسب مستوى اشتراكك. لا نضمن دقة نصائح الذكاء الاصطناعي.'),
      _section(context, '٨. المحتوى والتقييمات',
          'يحتفظ المستخدمون بملكية المحتوى الذي ينشئونه. بنشر المحتوى، تمنح ورشة ترخيصاً غير حصري لعرضه. يجب ألا تحتوي التقييمات على محتوى مسيء أو مضلل. نحتفظ بالحق في مراجعة وإزالة المحتوى غير المناسب.'),
      _section(context, '٩. الخصوصية والبيانات',
          'يخضع استخدامك لورشة أيضاً لسياسة الخصوصية الخاصة بنا. نجمع بيانات الموقع لتوفير ميزة الورش القريبة. تُخزن معلومات المركبات بشكل آمن وتُستخدم فقط لأغراض الخدمة. لا نبيع البيانات الشخصية لأطراف ثالثة.'),
      _section(context, '١٠. حدود المسؤولية',
          'تعمل ورشة كمنصة تربط العملاء بالورش. لسنا مسؤولين عن جودة خدمات الورش. لسنا مسؤولين عن النزاعات بين العملاء والورش. مسؤوليتنا محدودة برسوم الاشتراك المدفوعة خلال الـ ١٢ شهراً السابقة.'),
      _section(context, '١١. الإنهاء',
          'يمكنك حذف حسابك في أي وقت من إعدادات التطبيق. قد نعلق أو ننهي الحسابات المخالفة. عند الإنهاء، تُحفظ بياناتك لمدة ٣٠ يوماً قبل الحذف النهائي. لن تُسترد الاشتراكات النشطة عند الإنهاء الطوعي.'),
      _section(context, '١٢. القانون الحاكم',
          'تخضع هذه الشروط لقوانين جمهورية مصر العربية. تُحل أي نزاعات من خلال المحاكم المختصة في القاهرة. قد تُحدث هذه الشروط من وقت لآخر. يعتبر الاستمرار في استخدام التطبيق قبولاً للشروط المحدثة.'),
      _section(context, '١٣. التواصل',
          'لأي استفسارات حول هذه الشروط، تواصل معنا عبر:\nالبريد الإلكتروني: support@warsha.app\nالعنوان: القاهرة، مصر'),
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
