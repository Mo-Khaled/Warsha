/**
 * Strings that exist only in the React Native app. Most are English text the
 * Flutter app hardcoded (so Arabic users saw English); a few are new UI.
 * Kept apart from locales/*.json, which mirror the Flutter ARB files and get
 * overwritten by `npm run i18n:sync`.
 */
export const extraEn = {
  back: 'Back',
  tryAgain: 'Try Again',
  phoneRequired: 'Phone number is required',
  phoneInvalidEgypt: 'Enter a valid Egyptian mobile number\n(e.g. 01012345678)',
  phoneAlreadyUsed:
    'This phone number is already associated with an existing account. Please sign in or use a different phone number.',
  emailAlreadyUsed:
    'This email address is already associated with an existing account. Please sign in or use a different email.',
  otpSentTo: 'If this email address is associated with an account, a 6-digit verification code has been sent to',
  otpExpiryHint: 'The code expires in 5 minutes.',
  loginOtpTitle: 'Confirm it’s you',
  loginOtpSentTo: 'For your security, we sent a 6-digit sign-in code to',
  loginOtpResendHint: 'To get a new code, go back and sign in again.',
  newPasswordSection: 'New password',
  accountDisabledTitle: 'Account Disabled',
  accountDisabledHeading: 'Your account has been disabled',
  accountDisabledBody: 'Please contact our support team so we can help resolve this issue.',
  emailSupport: 'Email Support',
  accountDisabledMailSubject: 'Account Disabled - Help Needed',
  maintenanceTitle: 'Warsha is under maintenance',
  maintenanceDefault: "We're performing scheduled maintenance. Please check back soon.",
  unexpectedError: 'An unexpected error occurred',
  noConnection: 'No internet connection',
  phaseComingSoon: 'This part of the app is being moved to the new version. It will be available soon.',
  splashTagline: 'Your trusted workshop, one tap away.',
  passwordMustContain: 'Your password must contain:',
  checkSpam: "Can't find it? Check your spam folder.",
  showPassword: 'Show password',
  hidePassword: 'Hide password',
};

export const extraAr: typeof extraEn = {
  back: 'رجوع',
  tryAgain: 'حاول مرة أخرى',
  phoneRequired: 'رقم الهاتف مطلوب',
  phoneInvalidEgypt: 'أدخل رقم موبايل مصري صحيح\n(مثال: 01012345678)',
  phoneAlreadyUsed: 'رقم الهاتف هذا مرتبط بحساب موجود بالفعل. سجّل الدخول أو استخدم رقمًا آخر.',
  emailAlreadyUsed: 'البريد الإلكتروني هذا مرتبط بحساب موجود بالفعل. سجّل الدخول أو استخدم بريدًا آخر.',
  otpSentTo: 'إذا كان هذا البريد مرتبطًا بحساب، فقد أرسلنا رمز تحقق من ٦ أرقام إلى',
  otpExpiryHint: 'تنتهي صلاحية الرمز خلال ٥ دقائق.',
  loginOtpTitle: 'تأكيد هويتك',
  loginOtpSentTo: 'لحماية حسابك، أرسلنا رمز دخول من ٦ أرقام إلى',
  loginOtpResendHint: 'للحصول على رمز جديد، ارجع وسجّل الدخول مرة أخرى.',
  newPasswordSection: 'كلمة المرور الجديدة',
  accountDisabledTitle: 'الحساب معطّل',
  accountDisabledHeading: 'تم تعطيل حسابك',
  accountDisabledBody: 'يرجى التواصل مع فريق الدعم لمساعدتك في حل المشكلة.',
  emailSupport: 'راسل الدعم',
  accountDisabledMailSubject: 'Account Disabled - Help Needed',
  maintenanceTitle: 'ورشة قيد الصيانة',
  maintenanceDefault: 'نقوم بأعمال صيانة مجدولة. يرجى المحاولة لاحقًا.',
  unexpectedError: 'حدث خطأ غير متوقع',
  noConnection: 'لا يوجد اتصال بالإنترنت',
  phaseComingSoon: 'يتم نقل هذا الجزء من التطبيق إلى الإصدار الجديد، وسيكون متاحًا قريبًا.',
  splashTagline: 'ورشتك الموثوقة على بُعد لمسة.',
  passwordMustContain: 'يجب أن تحتوي كلمة المرور على:',
  checkSpam: 'لم تجده؟ تحقق من مجلد الرسائل غير المرغوب فيها.',
  showPassword: 'إظهار كلمة المرور',
  hidePassword: 'إخفاء كلمة المرور',
};
