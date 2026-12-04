/**
 * Legal text, extracted from warsha_app/lib/features/legal/presentation/screens/*.dart.
 */
export interface LegalSection { title: string; body: string }
export interface LegalDoc { lastUpdated: string; en: LegalSection[]; ar: LegalSection[] }

export const terms: LegalDoc = {
  "lastUpdated": "2026-06-27",
  "en": [
    {
      "title": "1. Introduction",
      "body": "Welcome to Warsha (\"the App\"). By using Warsha, you agree to these Terms and Conditions. Warsha is a car workshop and maintenance platform that connects vehicle owners with auto repair workshops. These terms govern your use of the App, whether as a Customer, Workshop Owner, or Administrator."
    },
    {
      "title": "2. User Accounts",
      "body": "You must register an account to use Warsha. You are responsible for maintaining the confidentiality of your account credentials. You must provide accurate and complete information during registration. Each user may only maintain one account. We reserve the right to suspend or terminate accounts that violate these terms."
    },
    {
      "title": "3. Customer Terms",
      "body": "As a Customer, you may search for workshops, book services, manage vehicles, and leave reviews. All bookings are subject to workshop availability and confirmation. You agree to arrive at the scheduled time or cancel at least 24 hours in advance. Reviews must be honest, relevant, and based on actual service experiences."
    },
    {
      "title": "4. Workshop Owner Terms",
      "body": "As a Workshop Owner, you must provide accurate information about your workshop, including services offered, working hours, and location. You agree to honor confirmed bookings. Workshop listings are subject to admin approval. You must maintain professional standards and respond to customer inquiries promptly."
    },
    {
      "title": "5. Booking Policy",
      "body": "Bookings are created through the App and require workshop confirmation. Customers may cancel pending bookings at any time. Confirmed bookings should be cancelled at least 24 hours before the scheduled time. Workshops may reject booking requests with valid reasons. Completed jobs may be reviewed by customers."
    },
    {
      "title": "6. Payment Terms",
      "body": "Warsha offers subscription plans with different feature tiers (Free, Basic, Premium). Subscription fees are billed monthly through supported payment gateways (Stripe, Paymob, Fawry). Subscriptions auto-renew unless cancelled. Refunds are handled according to the payment gateway policies. Workshop service payments are handled directly between customers and workshops."
    },
    {
      "title": "7. AI Assistant",
      "body": "The AI Assistant provides vehicle-related advice based on the information you provide. AI responses are for informational purposes only and should not replace professional mechanical diagnosis. Daily message limits apply based on your subscription tier. We do not guarantee the accuracy of AI-generated advice."
    },
    {
      "title": "8. Content & Reviews",
      "body": "Users retain ownership of content they create (reviews, photos, descriptions). By posting content, you grant Warsha a non-exclusive license to display it within the App. Reviews must not contain defamatory, offensive, or misleading content. We reserve the right to moderate and remove inappropriate content."
    },
    {
      "title": "9. Privacy & Data",
      "body": "Your use of Warsha is also governed by our Privacy Policy. We collect location data to provide nearby workshop features. Vehicle information is stored securely and used only for service purposes. We do not sell personal data to third parties."
    },
    {
      "title": "10. Limitation of Liability",
      "body": "Warsha acts as a platform connecting customers and workshops. We are not responsible for the quality of workshop services. We are not liable for disputes between customers and workshops. Our liability is limited to the subscription fees paid in the preceding 12 months."
    },
    {
      "title": "11. Termination",
      "body": "You may delete your account at any time through the App settings. We may suspend or terminate accounts that violate these terms. Upon termination, your data will be retained for 30 days before permanent deletion. Active subscriptions will not be refunded upon voluntary termination."
    },
    {
      "title": "12. Governing Law",
      "body": "These terms are governed by the laws of the Arab Republic of Egypt. Any disputes shall be resolved through the competent courts in Cairo, Egypt. These terms may be updated from time to time. Continued use of the App constitutes acceptance of updated terms."
    },
    {
      "title": "13. Contact",
      "body": "For questions about these terms, contact us at:\nEmail: support@warsha.app\nAddress: Cairo, Egypt"
    }
  ],
  "ar": [
    {
      "title": "١. المقدمة",
      "body": "مرحباً بك في ورشة (\"التطبيق\"). باستخدامك لتطبيق ورشة، فإنك توافق على هذه الشروط والأحكام. ورشة هي منصة لصيانة السيارات تربط أصحاب المركبات بورش الإصلاح. تحكم هذه الشروط استخدامك للتطبيق سواء كنت عميلاً أو صاحب ورشة أو مديراً."
    },
    {
      "title": "٢. حسابات المستخدمين",
      "body": "يجب عليك التسجيل لاستخدام ورشة. أنت مسؤول عن الحفاظ على سرية بيانات حسابك. يجب تقديم معلومات دقيقة وكاملة عند التسجيل. يحق لكل مستخدم امتلاك حساب واحد فقط. نحتفظ بالحق في تعليق أو إنهاء الحسابات المخالفة."
    },
    {
      "title": "٣. شروط العملاء",
      "body": "بصفتك عميلاً، يمكنك البحث عن ورش والحجز وإدارة مركباتك وكتابة التقييمات. جميع الحجوزات خاضعة لتوفر الورشة وتأكيدها. توافق على الحضور في الموعد المحدد أو الإلغاء قبل ٢٤ ساعة على الأقل. يجب أن تكون التقييمات صادقة ومبنية على تجارب فعلية."
    },
    {
      "title": "٤. شروط أصحاب الورش",
      "body": "بصفتك صاحب ورشة، يجب تقديم معلومات دقيقة عن ورشتك بما في ذلك الخدمات وساعات العمل والموقع. توافق على الالتزام بالحجوزات المؤكدة. قوائم الورش خاضعة لموافقة الإدارة. يجب الحفاظ على معايير مهنية والرد على استفسارات العملاء بسرعة."
    },
    {
      "title": "٥. سياسة الحجز",
      "body": "يتم إنشاء الحجوزات من خلال التطبيق وتتطلب تأكيد الورشة. يمكن للعملاء إلغاء الحجوزات المعلقة في أي وقت. يجب إلغاء الحجوزات المؤكدة قبل ٢٤ ساعة من الموعد. يمكن للورش رفض طلبات الحجز لأسباب مشروعة. يمكن للعملاء تقييم الأعمال المكتملة."
    },
    {
      "title": "٦. شروط الدفع",
      "body": "تقدم ورشة خطط اشتراك بمستويات مختلفة (مجاني، أساسي، متميز). رسوم الاشتراك تُحصّل شهرياً عبر بوابات الدفع المدعومة. تتجدد الاشتراكات تلقائياً ما لم يتم إلغاؤها. تُعالج المبالغ المستردة وفقاً لسياسات بوابة الدفع. مدفوعات خدمات الورشة تتم مباشرة بين العملاء والورش."
    },
    {
      "title": "٧. مساعد الذكاء الاصطناعي",
      "body": "يقدم مساعد الذكاء الاصطناعي نصائح متعلقة بالمركبات بناءً على المعلومات المقدمة. ردود الذكاء الاصطناعي لأغراض إعلامية فقط ولا تغني عن التشخيص المهني. تُطبق حدود الرسائل اليومية حسب مستوى اشتراكك. لا نضمن دقة نصائح الذكاء الاصطناعي."
    },
    {
      "title": "٨. المحتوى والتقييمات",
      "body": "يحتفظ المستخدمون بملكية المحتوى الذي ينشئونه. بنشر المحتوى، تمنح ورشة ترخيصاً غير حصري لعرضه. يجب ألا تحتوي التقييمات على محتوى مسيء أو مضلل. نحتفظ بالحق في مراجعة وإزالة المحتوى غير المناسب."
    },
    {
      "title": "٩. الخصوصية والبيانات",
      "body": "يخضع استخدامك لورشة أيضاً لسياسة الخصوصية الخاصة بنا. نجمع بيانات الموقع لتوفير ميزة الورش القريبة. تُخزن معلومات المركبات بشكل آمن وتُستخدم فقط لأغراض الخدمة. لا نبيع البيانات الشخصية لأطراف ثالثة."
    },
    {
      "title": "١٠. حدود المسؤولية",
      "body": "تعمل ورشة كمنصة تربط العملاء بالورش. لسنا مسؤولين عن جودة خدمات الورش. لسنا مسؤولين عن النزاعات بين العملاء والورش. مسؤوليتنا محدودة برسوم الاشتراك المدفوعة خلال الـ ١٢ شهراً السابقة."
    },
    {
      "title": "١١. الإنهاء",
      "body": "يمكنك حذف حسابك في أي وقت من إعدادات التطبيق. قد نعلق أو ننهي الحسابات المخالفة. عند الإنهاء، تُحفظ بياناتك لمدة ٣٠ يوماً قبل الحذف النهائي. لن تُسترد الاشتراكات النشطة عند الإنهاء الطوعي."
    },
    {
      "title": "١٢. القانون الحاكم",
      "body": "تخضع هذه الشروط لقوانين جمهورية مصر العربية. تُحل أي نزاعات من خلال المحاكم المختصة في القاهرة. قد تُحدث هذه الشروط من وقت لآخر. يعتبر الاستمرار في استخدام التطبيق قبولاً للشروط المحدثة."
    },
    {
      "title": "١٣. التواصل",
      "body": "لأي استفسارات حول هذه الشروط، تواصل معنا عبر:\nالبريد الإلكتروني: support@warsha.app\nالعنوان: القاهرة، مصر"
    }
  ]
};

export const privacy: LegalDoc = {
  "lastUpdated": "2026-06-27",
  "en": [
    {
      "title": "1. Data Collection",
      "body": "We collect the following information when you use Warsha:\n• Account information: name, email, phone number, profile photo\n• Vehicle data: make, model, year, plate number, mileage, color\n• Location data: GPS coordinates for nearby workshop search\n• Booking history: service records, dates, workshop interactions\n• AI conversation data: questions and responses about your vehicles\n• Device information: device type, OS version, app version"
    },
    {
      "title": "2. How We Use Your Data",
      "body": "We use your information to:\n• Provide and improve the Warsha platform services\n• Connect you with workshops and manage bookings\n• Provide AI-powered vehicle advice\n• Send booking confirmations, reminders, and notifications\n• Process subscription payments through secure gateways\n• Analyze usage patterns to improve the app experience\n• Ensure platform security and prevent fraud"
    },
    {
      "title": "3. Data Sharing",
      "body": "We share your data only in these circumstances:\n• With workshops: your name and vehicle info when you book a service\n• With payment processors: Stripe, Paymob, or Fawry for transactions\n• With AI service providers: anonymized vehicle questions for AI responses\n• Legal requirements: when required by Egyptian law or court order\n\nWe never sell your personal data to advertisers or data brokers."
    },
    {
      "title": "4. Data Security",
      "body": "We implement industry-standard security measures:\n• All data transmitted over HTTPS (TLS encryption)\n• Passwords are hashed using BCrypt (never stored in plaintext)\n• JWT tokens for secure authentication with automatic expiration\n• Secure token storage on device (Keychain/EncryptedSharedPreferences)\n• Database hosted on secured cloud infrastructure\n• Redis caching with encrypted connections\n• Regular security audits and vulnerability assessments"
    },
    {
      "title": "5. Data Retention",
      "body": "• Active accounts: data retained while account is active\n• Deleted accounts: data purged within 30 days of account deletion\n• Booking records: retained for 2 years for service history\n• AI conversations: deleted upon user request or account deletion\n• Payment records: retained as required by financial regulations"
    },
    {
      "title": "6. Your Rights",
      "body": "Under applicable data protection laws, you have the right to:\n• Access: request a copy of your personal data\n• Correction: update inaccurate information via app settings\n• Deletion: delete your account and associated data\n• Portability: request your data in a machine-readable format\n• Withdrawal: revoke consent for optional data processing\n• Objection: object to data processing for marketing purposes"
    },
    {
      "title": "7. Location Data",
      "body": "We collect location data only when:\n• You explicitly search for nearby workshops\n• A workshop owner sets their workshop location\n\nLocation data is not collected in the background. You can revoke location permission at any time through your device settings."
    },
    {
      "title": "8. Children's Privacy",
      "body": "Warsha is not intended for users under 18 years of age. We do not knowingly collect data from minors. If we discover that a minor has created an account, we will promptly delete it."
    },
    {
      "title": "9. Third-Party Services",
      "body": "Warsha integrates with third-party services that have their own privacy policies:\n• Stripe (stripe.com/privacy) - payment processing\n• Paymob (paymob.com/privacy) - payment processing\n• Fawry (fawry.com/privacy) - payment processing\n• Google Maps - location and mapping services"
    },
    {
      "title": "10. Updates to This Policy",
      "body": "We may update this Privacy Policy from time to time. We will notify you of significant changes through the app or via email. Continued use of Warsha after changes constitutes acceptance of the updated policy."
    },
    {
      "title": "11. Contact Us",
      "body": "For privacy-related questions or to exercise your rights:\nEmail: privacy@warsha.app\nAddress: Cairo, Egypt\n\nData Protection Officer: dpo@warsha.app"
    }
  ],
  "ar": [
    {
      "title": "١. جمع البيانات",
      "body": "نجمع المعلومات التالية عند استخدامك لورشة:\n• معلومات الحساب: الاسم، البريد الإلكتروني، رقم الهاتف، صورة الملف الشخصي\n• بيانات المركبة: الماركة، الموديل، السنة، رقم اللوحة، المسافة المقطوعة، اللون\n• بيانات الموقع: إحداثيات GPS للبحث عن الورش القريبة\n• سجل الحجوزات: سجلات الخدمة والتواريخ والتفاعلات مع الورش\n• بيانات محادثات الذكاء الاصطناعي: الأسئلة والإجابات حول مركباتك\n• معلومات الجهاز: نوع الجهاز، إصدار نظام التشغيل، إصدار التطبيق"
    },
    {
      "title": "٢. كيف نستخدم بياناتك",
      "body": "نستخدم معلوماتك لـ:\n• تقديم وتحسين خدمات منصة ورشة\n• ربطك بالورش وإدارة الحجوزات\n• تقديم نصائح مركبات مدعومة بالذكاء الاصطناعي\n• إرسال تأكيدات الحجز والتذكيرات والإشعارات\n• معالجة مدفوعات الاشتراك عبر بوابات دفع آمنة\n• تحليل أنماط الاستخدام لتحسين تجربة التطبيق\n• ضمان أمان المنصة ومنع الاحتيال"
    },
    {
      "title": "٣. مشاركة البيانات",
      "body": "نشارك بياناتك فقط في هذه الحالات:\n• مع الورش: اسمك ومعلومات مركبتك عند حجز خدمة\n• مع معالجي الدفع: Stripe أو Paymob أو Fawry للمعاملات\n• مع مزودي خدمة الذكاء الاصطناعي: أسئلة مجهولة الهوية للحصول على ردود\n• المتطلبات القانونية: عندما يتطلب القانون المصري أو أمر المحكمة ذلك\n\nلا نبيع بياناتك الشخصية أبداً للمعلنين أو وسطاء البيانات."
    },
    {
      "title": "٤. أمان البيانات",
      "body": "نطبق إجراءات أمان معيارية:\n• جميع البيانات تُنقل عبر HTTPS (تشفير TLS)\n• كلمات المرور مُشفرة باستخدام BCrypt (لا تُخزن أبداً كنص عادي)\n• رموز JWT للمصادقة الآمنة مع انتهاء صلاحية تلقائي\n• تخزين آمن للرموز على الجهاز\n• قاعدة البيانات مستضافة على بنية تحتية سحابية آمنة\n• تدقيقات أمنية منتظمة وتقييمات للثغرات"
    },
    {
      "title": "٥. الاحتفاظ بالبيانات",
      "body": "• الحسابات النشطة: تُحفظ البيانات طالما الحساب نشط\n• الحسابات المحذوفة: تُحذف البيانات خلال ٣٠ يوماً من حذف الحساب\n• سجلات الحجز: تُحفظ لمدة سنتين لسجل الخدمة\n• محادثات الذكاء الاصطناعي: تُحذف عند طلب المستخدم أو حذف الحساب\n• سجلات الدفع: تُحفظ وفقاً للوائح المالية"
    },
    {
      "title": "٦. حقوقك",
      "body": "بموجب قوانين حماية البيانات المعمول بها، لديك الحق في:\n• الوصول: طلب نسخة من بياناتك الشخصية\n• التصحيح: تحديث المعلومات غير الدقيقة عبر إعدادات التطبيق\n• الحذف: حذف حسابك والبيانات المرتبطة\n• النقل: طلب بياناتك بتنسيق قابل للقراءة آلياً\n• السحب: سحب الموافقة على المعالجة الاختيارية\n• الاعتراض: الاعتراض على معالجة البيانات لأغراض تسويقية"
    },
    {
      "title": "٧. بيانات الموقع",
      "body": "نجمع بيانات الموقع فقط عندما:\n• تبحث صراحة عن ورش قريبة\n• يحدد صاحب ورشة موقع ورشته\n\nلا تُجمع بيانات الموقع في الخلفية. يمكنك إلغاء إذن الموقع في أي وقت من إعدادات جهازك."
    },
    {
      "title": "٨. خصوصية الأطفال",
      "body": "ورشة غير مخصصة للمستخدمين تحت ١٨ عاماً. لا نجمع بيانات من القاصرين عمداً. إذا اكتشفنا أن قاصراً أنشأ حساباً، سنحذفه فوراً."
    },
    {
      "title": "٩. خدمات الطرف الثالث",
      "body": "تتكامل ورشة مع خدمات طرف ثالث لها سياسات خصوصية خاصة:\n• Stripe - معالجة المدفوعات\n• Paymob - معالجة المدفوعات\n• Fawry - معالجة المدفوعات\n• خرائط جوجل - خدمات الموقع والخرائط"
    },
    {
      "title": "١٠. تحديثات هذه السياسة",
      "body": "قد نحدث سياسة الخصوصية هذه من وقت لآخر. سنُخطرك بالتغييرات المهمة عبر التطبيق أو البريد الإلكتروني. يُعتبر الاستمرار في استخدام ورشة بعد التغييرات قبولاً للسياسة المحدثة."
    },
    {
      "title": "١١. تواصل معنا",
      "body": "لأسئلة الخصوصية أو لممارسة حقوقك:\nالبريد الإلكتروني: privacy@warsha.app\nالعنوان: القاهرة، مصر\n\nمسؤول حماية البيانات: dpo@warsha.app"
    }
  ]
};
