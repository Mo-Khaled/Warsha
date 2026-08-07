import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S? of(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'ورشة'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @rememberMe.
  ///
  /// In ar, this message translates to:
  /// **'تذكرني'**
  String get rememberMe;

  /// No description provided for @register.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get register;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @fullNameArabic.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل (بالعربية)'**
  String get fullNameArabic;

  /// No description provided for @fullNameArabicHint.
  ///
  /// In ar, this message translates to:
  /// **'اختياري — يظهر بدلاً من اسمك أعلاه عندما يكون التطبيق باللغة العربية'**
  String get fullNameArabicHint;

  /// No description provided for @customer.
  ///
  /// In ar, this message translates to:
  /// **'عميل'**
  String get customer;

  /// No description provided for @workshopOwner.
  ///
  /// In ar, this message translates to:
  /// **'صاحب ورشة'**
  String get workshopOwner;

  /// No description provided for @admin.
  ///
  /// In ar, this message translates to:
  /// **'مسؤول'**
  String get admin;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحبا بك في ورشة'**
  String get welcome;

  /// No description provided for @onboardingTitle1.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ورشة'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن أفضل الورش القريبة منك'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In ar, this message translates to:
  /// **'احجز موعدك'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In ar, this message translates to:
  /// **'احجز موعد صيانة سيارتك بسهولة'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In ar, this message translates to:
  /// **'تابع حالة سيارتك'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In ar, this message translates to:
  /// **'تابع حالة صيانة سيارتك لحظة بلحظة'**
  String get onboardingDesc3;

  /// No description provided for @getStarted.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get getStarted;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get skip;

  /// No description provided for @signInToContinue.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول للمتابعة'**
  String get signInToContinue;

  /// No description provided for @guestUserFallback.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم'**
  String get guestUserFallback;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟'**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get dontHaveAccount;

  /// No description provided for @registerAs.
  ///
  /// In ar, this message translates to:
  /// **'سجل كـ'**
  String get registerAs;

  /// No description provided for @myVehicles.
  ///
  /// In ar, this message translates to:
  /// **'سياراتي'**
  String get myVehicles;

  /// No description provided for @addVehicle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سيارة'**
  String get addVehicle;

  /// No description provided for @editVehicle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل السيارة'**
  String get editVehicle;

  /// No description provided for @brand.
  ///
  /// In ar, this message translates to:
  /// **'الماركة'**
  String get brand;

  /// No description provided for @model.
  ///
  /// In ar, this message translates to:
  /// **'الموديل'**
  String get model;

  /// No description provided for @year.
  ///
  /// In ar, this message translates to:
  /// **'السنة'**
  String get year;

  /// No description provided for @plateNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم اللوحة'**
  String get plateNumber;

  /// No description provided for @mileage.
  ///
  /// In ar, this message translates to:
  /// **'المسافة المقطوعة'**
  String get mileage;

  /// No description provided for @color.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get color;

  /// No description provided for @transmissionType.
  ///
  /// In ar, this message translates to:
  /// **'ناقل الحركة'**
  String get transmissionType;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @searchWorkshops.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ورشة'**
  String get searchWorkshops;

  /// No description provided for @nearby.
  ///
  /// In ar, this message translates to:
  /// **'ورش قريبة'**
  String get nearby;

  /// No description provided for @nearbyWorkshops.
  ///
  /// In ar, this message translates to:
  /// **'ورش قريبة منك'**
  String get nearbyWorkshops;

  /// No description provided for @bookNow.
  ///
  /// In ar, this message translates to:
  /// **'احجز الآن'**
  String get bookNow;

  /// No description provided for @myBookings.
  ///
  /// In ar, this message translates to:
  /// **'حجوزاتي'**
  String get myBookings;

  /// No description provided for @bookingRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الحجز'**
  String get bookingRequests;

  /// No description provided for @createBooking.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حجز'**
  String get createBooking;

  /// No description provided for @selectVehicle.
  ///
  /// In ar, this message translates to:
  /// **'اختر السيارة'**
  String get selectVehicle;

  /// No description provided for @selectService.
  ///
  /// In ar, this message translates to:
  /// **'اختر الخدمة'**
  String get selectService;

  /// No description provided for @selectDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر التاريخ'**
  String get selectDate;

  /// No description provided for @selectTime.
  ///
  /// In ar, this message translates to:
  /// **'اختر الوقت'**
  String get selectTime;

  /// No description provided for @notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get notes;

  /// No description provided for @pending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get pending;

  /// No description provided for @confirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get confirmed;

  /// No description provided for @cancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get cancelled;

  /// No description provided for @completed.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get completed;

  /// No description provided for @rejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get rejected;

  /// No description provided for @waiting.
  ///
  /// In ar, this message translates to:
  /// **'في الانتظار'**
  String get waiting;

  /// No description provided for @inProgress.
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get inProgress;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get markAllRead;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف الشخصي'**
  String get editProfile;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get newPassword;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @logoutAll.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج من جميع الأجهزة'**
  String get logoutAll;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccount;

  /// No description provided for @aiAssistant.
  ///
  /// In ar, this message translates to:
  /// **'المساعد الذكي'**
  String get aiAssistant;

  /// No description provided for @askAboutYourCar.
  ///
  /// In ar, this message translates to:
  /// **'اسأل عن سيارتك'**
  String get askAboutYourCar;

  /// No description provided for @typeYourQuestion.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سؤالك...'**
  String get typeYourQuestion;

  /// No description provided for @reviews.
  ///
  /// In ar, this message translates to:
  /// **'التقييمات'**
  String get reviews;

  /// No description provided for @myReviews.
  ///
  /// In ar, this message translates to:
  /// **'تقييماتي'**
  String get myReviews;

  /// No description provided for @writeReview.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تقييم'**
  String get writeReview;

  /// No description provided for @replyToReview.
  ///
  /// In ar, this message translates to:
  /// **'رد على التقييم'**
  String get replyToReview;

  /// No description provided for @rating.
  ///
  /// In ar, this message translates to:
  /// **'التقييم'**
  String get rating;

  /// No description provided for @comment.
  ///
  /// In ar, this message translates to:
  /// **'تعليق'**
  String get comment;

  /// No description provided for @jobs.
  ///
  /// In ar, this message translates to:
  /// **'الأعمال'**
  String get jobs;

  /// No description provided for @myJobs.
  ///
  /// In ar, this message translates to:
  /// **'أعمالي'**
  String get myJobs;

  /// No description provided for @workshopJobs.
  ///
  /// In ar, this message translates to:
  /// **'أعمال الورشة'**
  String get workshopJobs;

  /// No description provided for @updateStatus.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الحالة'**
  String get updateStatus;

  /// No description provided for @addNote.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ملاحظة'**
  String get addNote;

  /// No description provided for @dashboard.
  ///
  /// In ar, this message translates to:
  /// **'لوحة التحكم'**
  String get dashboard;

  /// No description provided for @totalVehicles.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي السيارات'**
  String get totalVehicles;

  /// No description provided for @upcomingBookings.
  ///
  /// In ar, this message translates to:
  /// **'الحجوزات القادمة'**
  String get upcomingBookings;

  /// No description provided for @unreadNotifications.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات غير مقروءة'**
  String get unreadNotifications;

  /// No description provided for @serviceReminders.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات الصيانة'**
  String get serviceReminders;

  /// No description provided for @todaysBookings.
  ///
  /// In ar, this message translates to:
  /// **'حجوزات اليوم'**
  String get todaysBookings;

  /// No description provided for @activeJobs.
  ///
  /// In ar, this message translates to:
  /// **'أعمال نشطة'**
  String get activeJobs;

  /// No description provided for @totalCustomers.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي العملاء'**
  String get totalCustomers;

  /// No description provided for @averageRating.
  ///
  /// In ar, this message translates to:
  /// **'متوسط التقييم'**
  String get averageRating;

  /// No description provided for @recentReviews.
  ///
  /// In ar, this message translates to:
  /// **'أحدث التقييمات'**
  String get recentReviews;

  /// No description provided for @myWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'ورشتي'**
  String get myWorkshop;

  /// No description provided for @createWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء ورشة'**
  String get createWorkshop;

  /// No description provided for @editWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الورشة'**
  String get editWorkshop;

  /// No description provided for @workshopName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الورشة'**
  String get workshopName;

  /// No description provided for @workshopDescription.
  ///
  /// In ar, this message translates to:
  /// **'وصف الورشة'**
  String get workshopDescription;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get address;

  /// No description provided for @services.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get services;

  /// No description provided for @selectAtLeastOneService.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار خدمة واحدة على الأقل'**
  String get selectAtLeastOneService;

  /// No description provided for @selectAtLeastOneBrand.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار ماركة واحدة على الأقل، أو تحديد أن هذه الورشة تعمل مع جميع الماركات'**
  String get selectAtLeastOneBrand;

  /// No description provided for @searchServices.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن الخدمات'**
  String get searchServices;

  /// No description provided for @servicesSelectedCount.
  ///
  /// In ar, this message translates to:
  /// **'تم اختيار {count}'**
  String servicesSelectedCount(int count);

  /// No description provided for @clearSelection.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get clearSelection;

  /// No description provided for @noServicesFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على خدمات'**
  String get noServicesFound;

  /// No description provided for @tryDifferentSearchTerm.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كلمة بحث مختلفة'**
  String get tryDifferentSearchTerm;

  /// No description provided for @otherServiceCategory.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get otherServiceCategory;

  /// No description provided for @photos.
  ///
  /// In ar, this message translates to:
  /// **'الصور'**
  String get photos;

  /// No description provided for @pendingApproval.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار الموافقة'**
  String get pendingApproval;

  /// No description provided for @approved.
  ///
  /// In ar, this message translates to:
  /// **'موافق عليه'**
  String get approved;

  /// No description provided for @suspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get suspended;

  /// No description provided for @noData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات'**
  String get noData;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @reject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get reject;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @submit.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get submit;

  /// No description provided for @error.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get error;

  /// No description provided for @networkError.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من اتصال الإنترنت'**
  String get networkError;

  /// No description provided for @sessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة، يرجى تسجيل الدخول مرة أخرى'**
  String get sessionExpired;

  /// No description provided for @unknownError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع'**
  String get unknownError;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAll;

  /// No description provided for @bookingCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الحجز'**
  String get bookingCancelled;

  /// No description provided for @bookingConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الحجز'**
  String get bookingConfirmed;

  /// No description provided for @bookingRejected.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الحجز'**
  String get bookingRejected;

  /// No description provided for @areYouSure.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد؟'**
  String get areYouSure;

  /// No description provided for @deleteVehicleConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف هذه السيارة؟'**
  String get deleteVehicleConfirm;

  /// No description provided for @cancelBookingConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إلغاء هذا الحجز؟'**
  String get cancelBookingConfirm;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف حسابك؟ لا يمكن التراجع عن هذا الإجراء.'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountReviewNotice.
  ///
  /// In ar, this message translates to:
  /// **'سيقوم أحد المشرفين بمراجعة طلبك، وسيتم بعد ذلك حذف حسابك بالكامل. لا يمكن التراجع عن هذا الإجراء.'**
  String get deleteAccountReviewNotice;

  /// No description provided for @logoutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تسجيل الخروج؟'**
  String get logoutConfirm;

  /// No description provided for @km.
  ///
  /// In ar, this message translates to:
  /// **'كم'**
  String get km;

  /// No description provided for @conversations.
  ///
  /// In ar, this message translates to:
  /// **'المحادثات'**
  String get conversations;

  /// No description provided for @noConversations.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد محادثات'**
  String get noConversations;

  /// No description provided for @noVehicles.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سيارات'**
  String get noVehicles;

  /// No description provided for @noBookings.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حجوزات'**
  String get noBookings;

  /// No description provided for @noJobs.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أعمال'**
  String get noJobs;

  /// No description provided for @noReviews.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تقييمات'**
  String get noReviews;

  /// No description provided for @noNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات'**
  String get noNotifications;

  /// No description provided for @workshopNotApproved.
  ///
  /// In ar, this message translates to:
  /// **'الورشة في انتظار الموافقة'**
  String get workshopNotApproved;

  /// No description provided for @cannotDeleteVehicleWithBookings.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف سيارة لديها حجوزات نشطة'**
  String get cannotDeleteVehicleWithBookings;

  /// No description provided for @open.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get closed;

  /// No description provided for @toggleOpen.
  ///
  /// In ar, this message translates to:
  /// **'تغيير حالة الورشة'**
  String get toggleOpen;

  /// No description provided for @workingHours.
  ///
  /// In ar, this message translates to:
  /// **'ساعات العمل'**
  String get workingHours;

  /// No description provided for @setWorkingHours.
  ///
  /// In ar, this message translates to:
  /// **'تعيين ساعات العمل'**
  String get setWorkingHours;

  /// No description provided for @openTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت الفتح'**
  String get openTime;

  /// No description provided for @closeTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت الإغلاق'**
  String get closeTime;

  /// No description provided for @locationUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد موقعك. سيتم إنشاء الورشة بدون إحداثيات دقيقة — يمكنك تحديثها لاحقاً.'**
  String get locationUnavailable;

  /// No description provided for @updateLocation.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الموقع'**
  String get updateLocation;

  /// No description provided for @detectMyLocation.
  ///
  /// In ar, this message translates to:
  /// **'تحديد موقعي الحالي'**
  String get detectMyLocation;

  /// No description provided for @locationDetected.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديد الموقع'**
  String get locationDetected;

  /// No description provided for @locationUpdateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد موقعك. يرجى المحاولة مرة أخرى.'**
  String get locationUpdateFailed;

  /// No description provided for @missingLocationBanner.
  ///
  /// In ar, this message translates to:
  /// **'أضف موقع ورشتك ورابط خرائط جوجل حتى يتمكن العملاء من العثور عليك في نتائج \"القريبة مني\".'**
  String get missingLocationBanner;

  /// No description provided for @dayClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلق في هذا اليوم'**
  String get dayClosed;

  /// No description provided for @sunday.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get sunday;

  /// No description provided for @monday.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get saturday;

  /// No description provided for @workshopCurrentlyOpen.
  ///
  /// In ar, this message translates to:
  /// **'الورشة مفتوحة حالياً'**
  String get workshopCurrentlyOpen;

  /// No description provided for @workshopCurrentlyClosed.
  ///
  /// In ar, this message translates to:
  /// **'الورشة مغلقة حالياً'**
  String get workshopCurrentlyClosed;

  /// No description provided for @goodMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير،'**
  String get goodMorning;

  /// No description provided for @quickActions.
  ///
  /// In ar, this message translates to:
  /// **'إجراءات سريعة'**
  String get quickActions;

  /// No description provided for @findAWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ورشة'**
  String get findAWorkshop;

  /// No description provided for @searchOrBrowseNearby.
  ///
  /// In ar, this message translates to:
  /// **'ابحث أو تصفح القريبة'**
  String get searchOrBrowseNearby;

  /// No description provided for @registerNewVehicle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل مركبة جديدة'**
  String get registerNewVehicle;

  /// No description provided for @askAboutYourVehicle.
  ///
  /// In ar, this message translates to:
  /// **'اسأل عن مركبتك'**
  String get askAboutYourVehicle;

  /// No description provided for @searchWorkshopsByName.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ورشة بالاسم'**
  String get searchWorkshopsByName;

  /// No description provided for @tapNearbyToFind.
  ///
  /// In ar, this message translates to:
  /// **'اضغط القريبة للبحث عن ورش بالقرب منك'**
  String get tapNearbyToFind;

  /// No description provided for @workshopsFound.
  ///
  /// In ar, this message translates to:
  /// **'تم العثور على {count} ورشة'**
  String workshopsFound(int count);

  /// No description provided for @searchByName.
  ///
  /// In ar, this message translates to:
  /// **'بحث بالاسم'**
  String get searchByName;

  /// No description provided for @about.
  ///
  /// In ar, this message translates to:
  /// **'عن الورشة'**
  String get about;

  /// No description provided for @bookAService.
  ///
  /// In ar, this message translates to:
  /// **'احجز خدمة'**
  String get bookAService;

  /// No description provided for @viewOnGoogleMaps.
  ///
  /// In ar, this message translates to:
  /// **'عرض على خرائط جوجل'**
  String get viewOnGoogleMaps;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In ar, this message translates to:
  /// **'إذن الموقع مطلوب للبحث القريب'**
  String get locationPermissionRequired;

  /// No description provided for @enableLocationServices.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تفعيل خدمات الموقع'**
  String get enableLocationServices;

  /// No description provided for @noNearbyWorkshopsShowingAll.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ورش قريبة — عرض كل الورش'**
  String get noNearbyWorkshopsShowingAll;

  /// No description provided for @locationServicesOffBanner.
  ///
  /// In ar, this message translates to:
  /// **'يبدو أن خدمات الموقع غير مفعّلة.'**
  String get locationServicesOffBanner;

  /// No description provided for @locationPermissionNeededBanner.
  ///
  /// In ar, this message translates to:
  /// **'إذن الموقع مطلوب لإظهار الورش القريبة.'**
  String get locationPermissionNeededBanner;

  /// No description provided for @openLocationSettingsAction.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get openLocationSettingsAction;

  /// No description provided for @deleteConversationTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذه المحادثة؟'**
  String get deleteConversationTitle;

  /// No description provided for @deleteConversationWarning.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف هذه المحادثة ورسائلها بشكل نهائي.'**
  String get deleteConversationWarning;

  /// No description provided for @deleteConversationFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف هذه المحادثة. يرجى المحاولة مرة أخرى.'**
  String get deleteConversationFailed;

  /// No description provided for @bookingDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الحجز'**
  String get bookingDetails;

  /// No description provided for @bookingConfirmedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الحجز'**
  String get bookingConfirmedTitle;

  /// No description provided for @backToHome.
  ///
  /// In ar, this message translates to:
  /// **'العودة للرئيسية'**
  String get backToHome;

  /// No description provided for @confirmBooking.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحجز'**
  String get confirmBooking;

  /// No description provided for @fillAllRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى ملء جميع الحقول المطلوبة'**
  String get fillAllRequired;

  /// No description provided for @fillAllDropdowns.
  ///
  /// In ar, this message translates to:
  /// **'يرجى ملء جميع القوائم المنسدلة'**
  String get fillAllDropdowns;

  /// No description provided for @notesOptional.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات (اختياري)'**
  String get notesOptional;

  /// No description provided for @anySpecialRequests.
  ///
  /// In ar, this message translates to:
  /// **'أي طلبات خاصة...'**
  String get anySpecialRequests;

  /// No description provided for @vehicleSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ المركبة'**
  String get vehicleSaved;

  /// No description provided for @saveVehicle.
  ///
  /// In ar, this message translates to:
  /// **'حفظ المركبة'**
  String get saveVehicle;

  /// No description provided for @failedToLoadVehicles.
  ///
  /// In ar, this message translates to:
  /// **'فشل في تحميل المركبات'**
  String get failedToLoadVehicles;

  /// No description provided for @jobDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل العمل'**
  String get jobDetails;

  /// No description provided for @notStarted.
  ///
  /// In ar, this message translates to:
  /// **'لم يبدأ'**
  String get notStarted;

  /// No description provided for @startJob.
  ///
  /// In ar, this message translates to:
  /// **'بدء العمل'**
  String get startJob;

  /// No description provided for @markComplete.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كمكتمل'**
  String get markComplete;

  /// No description provided for @writeAReview.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تقييم'**
  String get writeAReview;

  /// No description provided for @howWasYourExperience.
  ///
  /// In ar, this message translates to:
  /// **'كيف كانت تجربتك؟'**
  String get howWasYourExperience;

  /// No description provided for @tapToRate.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتقييم'**
  String get tapToRate;

  /// No description provided for @commentOptional.
  ///
  /// In ar, this message translates to:
  /// **'تعليق (اختياري)'**
  String get commentOptional;

  /// No description provided for @tellUsAboutExperience.
  ///
  /// In ar, this message translates to:
  /// **'أخبرنا عن تجربتك...'**
  String get tellUsAboutExperience;

  /// No description provided for @submitReview.
  ///
  /// In ar, this message translates to:
  /// **'إرسال التقييم'**
  String get submitReview;

  /// No description provided for @reviewSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال التقييم!'**
  String get reviewSubmitted;

  /// No description provided for @missingBookingId.
  ///
  /// In ar, this message translates to:
  /// **'معرّف الحجز مفقود'**
  String get missingBookingId;

  /// No description provided for @readAll.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الكل'**
  String get readAll;

  /// No description provided for @thinking.
  ///
  /// In ar, this message translates to:
  /// **'جاري التفكير...'**
  String get thinking;

  /// No description provided for @noConversationsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد محادثات بعد\nاسأل عن مركبتك!'**
  String get noConversationsYet;

  /// No description provided for @aiChat.
  ///
  /// In ar, this message translates to:
  /// **'محادثة الذكاء الاصطناعي'**
  String get aiChat;

  /// No description provided for @generalQuestion.
  ///
  /// In ar, this message translates to:
  /// **'سؤال عام'**
  String get generalQuestion;

  /// No description provided for @startFirstChat.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ محادثة'**
  String get startFirstChat;

  /// No description provided for @addVehicleFirstForAi.
  ///
  /// In ar, this message translates to:
  /// **'أضف مركبة أولاً للحصول على نصائح مخصصة لسيارتك.'**
  String get addVehicleFirstForAi;

  /// No description provided for @whichCarToAskAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن أي سيارة تريد السؤال؟'**
  String get whichCarToAskAbout;

  /// No description provided for @askGeneralQuestion.
  ///
  /// In ar, this message translates to:
  /// **'اسأل سؤالاً عاماً (بدون سيارة محددة)'**
  String get askGeneralQuestion;

  /// No description provided for @askFirstQuestionAbout.
  ///
  /// In ar, this message translates to:
  /// **'اسألني أي شيء عن سيارتك {vehicle}'**
  String askFirstQuestionAbout(String vehicle);

  /// No description provided for @askFirstQuestionGeneral.
  ///
  /// In ar, this message translates to:
  /// **'اسألني أي شيء عن العناية بالسيارات'**
  String get askFirstQuestionGeneral;

  /// No description provided for @suggestedQuestionNextService.
  ///
  /// In ar, this message translates to:
  /// **'متى موعد الصيانة القادمة؟'**
  String get suggestedQuestionNextService;

  /// No description provided for @suggestedQuestionCheckEngine.
  ///
  /// In ar, this message translates to:
  /// **'لماذا يظهر ضوء فحص المحرك؟'**
  String get suggestedQuestionCheckEngine;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get saveChanges;

  /// No description provided for @emailCantBeChanged.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير البريد الإلكتروني.'**
  String get emailCantBeChanged;

  /// No description provided for @profileUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الملف الشخصي'**
  String get profileUpdated;

  /// No description provided for @passwordUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث كلمة المرور'**
  String get passwordUpdated;

  /// No description provided for @confirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get confirmPassword;

  /// No description provided for @minSixChars.
  ///
  /// In ar, this message translates to:
  /// **'٦ أحرف على الأقل'**
  String get minSixChars;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمات المرور غير متطابقة'**
  String get passwordsDoNotMatch;

  /// No description provided for @updatePassword.
  ///
  /// In ar, this message translates to:
  /// **'تحديث كلمة المرور'**
  String get updatePassword;

  /// No description provided for @required.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get required;

  /// No description provided for @welcomeOwner.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً،'**
  String get welcomeOwner;

  /// No description provided for @noWorkshopYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ورشة بعد'**
  String get noWorkshopYet;

  /// No description provided for @noWorkshopYetSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ ملف ورشتك ليتمكن العملاء من العثور عليك وحجز الخدمات وإرسال الطلبات إليك.'**
  String get noWorkshopYetSubtitle;

  /// No description provided for @avgRating.
  ///
  /// In ar, this message translates to:
  /// **'متوسط التقييم'**
  String get avgRating;

  /// No description provided for @yourReply.
  ///
  /// In ar, this message translates to:
  /// **'ردك'**
  String get yourReply;

  /// No description provided for @reply.
  ///
  /// In ar, this message translates to:
  /// **'رد'**
  String get reply;

  /// No description provided for @writeYourReply.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ردك...'**
  String get writeYourReply;

  /// No description provided for @send.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get send;

  /// No description provided for @workshopSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الورشة'**
  String get workshopSaved;

  /// No description provided for @workingHoursSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ ساعات العمل'**
  String get workingHoursSaved;

  /// No description provided for @setWorkingHoursPromptTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدد ساعات عملك'**
  String get setWorkingHoursPromptTitle;

  /// No description provided for @setWorkingHoursPromptMessage.
  ///
  /// In ar, this message translates to:
  /// **'أخبر العملاء بمواعيد عملك حتى يتمكنوا من الحجز بثقة.'**
  String get setWorkingHoursPromptMessage;

  /// No description provided for @setWorkingHoursNow.
  ///
  /// In ar, this message translates to:
  /// **'تحديد ساعات العمل'**
  String get setWorkingHoursNow;

  /// No description provided for @noteSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم إضافة الملاحظة بنجاح'**
  String get noteSaved;

  /// No description provided for @replySent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الرد بنجاح'**
  String get replySent;

  /// No description provided for @bookingCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الحجز بنجاح'**
  String get bookingCreated;

  /// No description provided for @saveHours.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الساعات'**
  String get saveHours;

  /// No description provided for @adminPanel.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الإدارة'**
  String get adminPanel;

  /// No description provided for @needsAttention.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج انتباه'**
  String get needsAttention;

  /// No description provided for @management.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة'**
  String get management;

  /// No description provided for @manageUsers.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المستخدمين'**
  String get manageUsers;

  /// No description provided for @manageWorkshops.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الورش'**
  String get manageWorkshops;

  /// No description provided for @lookupsHub.
  ///
  /// In ar, this message translates to:
  /// **'مركز البيانات'**
  String get lookupsHub;

  /// No description provided for @broadcastNotification.
  ///
  /// In ar, this message translates to:
  /// **'إشعار عام'**
  String get broadcastNotification;

  /// No description provided for @pendingWorkshopApprovals.
  ///
  /// In ar, this message translates to:
  /// **'ورش بانتظار الموافقة'**
  String get pendingWorkshopApprovals;

  /// No description provided for @pendingWorkshopUpdates.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات ورش بانتظار المراجعة'**
  String get pendingWorkshopUpdates;

  /// No description provided for @reviewsToModerate.
  ///
  /// In ar, this message translates to:
  /// **'تقييمات بحاجة للمراجعة'**
  String get reviewsToModerate;

  /// No description provided for @users.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون'**
  String get users;

  /// No description provided for @workshops.
  ///
  /// In ar, this message translates to:
  /// **'الورش'**
  String get workshops;

  /// No description provided for @lookups.
  ///
  /// In ar, this message translates to:
  /// **'البيانات المرجعية'**
  String get lookups;

  /// No description provided for @active.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get active;

  /// No description provided for @disabled.
  ///
  /// In ar, this message translates to:
  /// **'معطّل'**
  String get disabled;

  /// No description provided for @suspend.
  ///
  /// In ar, this message translates to:
  /// **'تعليق'**
  String get suspend;

  /// No description provided for @restore.
  ///
  /// In ar, this message translates to:
  /// **'استعادة'**
  String get restore;

  /// No description provided for @pendingApprovals.
  ///
  /// In ar, this message translates to:
  /// **'الموافقات المعلقة'**
  String get pendingApprovals;

  /// No description provided for @pendingUpdates.
  ///
  /// In ar, this message translates to:
  /// **'التحديثات المعلقة'**
  String get pendingUpdates;

  /// No description provided for @noPendingApprovals.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد موافقات معلقة'**
  String get noPendingApprovals;

  /// No description provided for @noPendingUpdates.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحديثات معلقة'**
  String get noPendingUpdates;

  /// No description provided for @rejectWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'رفض الورشة'**
  String get rejectWorkshop;

  /// No description provided for @reasonForRejection.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض...'**
  String get reasonForRejection;

  /// No description provided for @approve.
  ///
  /// In ar, this message translates to:
  /// **'موافقة'**
  String get approve;

  /// No description provided for @reviewModeration.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة التقييمات'**
  String get reviewModeration;

  /// No description provided for @noReviewsToModerate.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تقييمات للمراجعة'**
  String get noReviewsToModerate;

  /// No description provided for @broadcast.
  ///
  /// In ar, this message translates to:
  /// **'بث'**
  String get broadcast;

  /// No description provided for @notificationType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الإشعار'**
  String get notificationType;

  /// No description provided for @system.
  ///
  /// In ar, this message translates to:
  /// **'نظام'**
  String get system;

  /// No description provided for @promotion.
  ///
  /// In ar, this message translates to:
  /// **'ترويج'**
  String get promotion;

  /// No description provided for @reminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير'**
  String get reminder;

  /// No description provided for @title.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get title;

  /// No description provided for @message.
  ///
  /// In ar, this message translates to:
  /// **'الرسالة'**
  String get message;

  /// No description provided for @sendNotification.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الإشعار'**
  String get sendNotification;

  /// No description provided for @notificationSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الإشعار!'**
  String get notificationSent;

  /// No description provided for @fillAllFields.
  ///
  /// In ar, this message translates to:
  /// **'يرجى ملء جميع الحقول'**
  String get fillAllFields;

  /// No description provided for @brandsAndModels.
  ///
  /// In ar, this message translates to:
  /// **'الماركات والموديلات'**
  String get brandsAndModels;

  /// No description provided for @colors.
  ///
  /// In ar, this message translates to:
  /// **'الألوان'**
  String get colors;

  /// No description provided for @addBrand.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ماركة'**
  String get addBrand;

  /// No description provided for @brandName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الماركة'**
  String get brandName;

  /// No description provided for @addColor.
  ///
  /// In ar, this message translates to:
  /// **'إضافة لون'**
  String get addColor;

  /// No description provided for @colorName.
  ///
  /// In ar, this message translates to:
  /// **'اسم اللون'**
  String get colorName;

  /// No description provided for @arabicColorName.
  ///
  /// In ar, this message translates to:
  /// **'اسم اللون بالعربية'**
  String get arabicColorName;

  /// No description provided for @editColor.
  ///
  /// In ar, this message translates to:
  /// **'تعديل اللون'**
  String get editColor;

  /// No description provided for @noBrandsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ماركات بعد'**
  String get noBrandsYet;

  /// No description provided for @noColorsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ألوان بعد'**
  String get noColorsYet;

  /// No description provided for @noServicesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خدمات بعد'**
  String get noServicesYet;

  /// No description provided for @termsAndConditions.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get termsAndConditions;

  /// No description provided for @privacyPolicy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyPolicy;

  /// No description provided for @iAccept.
  ///
  /// In ar, this message translates to:
  /// **'أوافق'**
  String get iAccept;

  /// No description provided for @lastUpdated.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث'**
  String get lastUpdated;

  /// No description provided for @selectLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اختر اللغة'**
  String get selectLanguage;

  /// No description provided for @chooseYourLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اختر اللغة التي تريد استخدامها في ورشة'**
  String get chooseYourLanguage;

  /// No description provided for @verifyYourEmail.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد البريد الإلكتروني'**
  String get verifyYourEmail;

  /// No description provided for @weSentCodeTo.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمز تحقق مكون من 6 أرقام إلى'**
  String get weSentCodeTo;

  /// No description provided for @verify.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get verify;

  /// No description provided for @didntGetCode.
  ///
  /// In ar, this message translates to:
  /// **'لم يصلك الرمز؟'**
  String get didntGetCode;

  /// No description provided for @resend.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال'**
  String get resend;

  /// No description provided for @resendIn.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال خلال 00:{seconds}'**
  String resendIn(int seconds);

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة المرور'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدك الإلكتروني وسنرسل لك رمز تحقق.'**
  String get forgotPasswordDescription;

  /// No description provided for @sendResetCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال رمز التحقق'**
  String get sendResetCode;

  /// No description provided for @resetPassword.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة المرور'**
  String get resetPassword;

  /// No description provided for @verificationCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق'**
  String get verificationCode;

  /// No description provided for @otpMustBeSixDigits.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز المكون من 6 أرقام'**
  String get otpMustBeSixDigits;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت إعادة تعيين كلمة المرور بنجاح'**
  String get passwordResetSuccess;

  /// No description provided for @passwordCannotBeSpaces.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن أن تكون كلمة المرور مسافات فقط'**
  String get passwordCannotBeSpaces;

  /// No description provided for @passwordRequirementLength.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل'**
  String get passwordRequirementLength;

  /// No description provided for @passwordRequirementUppercase.
  ///
  /// In ar, this message translates to:
  /// **'حرف كبير واحد على الأقل (A-Z)'**
  String get passwordRequirementUppercase;

  /// No description provided for @passwordRequirementLowercase.
  ///
  /// In ar, this message translates to:
  /// **'حرف صغير واحد على الأقل (a-z)'**
  String get passwordRequirementLowercase;

  /// No description provided for @passwordRequirementNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم واحد على الأقل (0-9)'**
  String get passwordRequirementNumber;

  /// No description provided for @passwordRequirementSpecial.
  ///
  /// In ar, this message translates to:
  /// **'رمز خاص واحد على الأقل (@\$!%*?&#)'**
  String get passwordRequirementSpecial;

  /// No description provided for @passwordStrengthVeryWeak.
  ///
  /// In ar, this message translates to:
  /// **'ضعيفة جدا'**
  String get passwordStrengthVeryWeak;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In ar, this message translates to:
  /// **'ضعيفة'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthGood.
  ///
  /// In ar, this message translates to:
  /// **'جيدة'**
  String get passwordStrengthGood;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In ar, this message translates to:
  /// **'قوية'**
  String get passwordStrengthStrong;

  /// No description provided for @loadingYourGarage.
  ///
  /// In ar, this message translates to:
  /// **'جاري تحميل المرآب...'**
  String get loadingYourGarage;

  /// No description provided for @otpResentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رمز تحقق جديد'**
  String get otpResentSuccess;

  /// No description provided for @workshopPendingApprovalMessage.
  ///
  /// In ar, this message translates to:
  /// **'ورشتك قيد مراجعة الإدارة.'**
  String get workshopPendingApprovalMessage;

  /// No description provided for @jobInfo.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المهمة'**
  String get jobInfo;

  /// No description provided for @workshop.
  ///
  /// In ar, this message translates to:
  /// **'الورشة'**
  String get workshop;

  /// No description provided for @service.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة'**
  String get service;

  /// No description provided for @vehicle.
  ///
  /// In ar, this message translates to:
  /// **'السيارة'**
  String get vehicle;

  /// No description provided for @date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get date;

  /// No description provided for @time.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get time;

  /// No description provided for @jobNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات المهمة'**
  String get jobNotes;

  /// No description provided for @theme.
  ///
  /// In ar, this message translates to:
  /// **'السمة'**
  String get theme;

  /// No description provided for @selectTheme.
  ///
  /// In ar, this message translates to:
  /// **'اختر السمة'**
  String get selectTheme;

  /// No description provided for @lightTheme.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In ar, this message translates to:
  /// **'إعداد الجهاز'**
  String get systemTheme;

  /// No description provided for @plateLetterRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل حرفًا عربيًا واحدًا على الأقل للوحة'**
  String get plateLetterRequired;

  /// No description provided for @plateNumberRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل أرقام اللوحة (مثال: 2594)'**
  String get plateNumberRequired;

  /// No description provided for @plateTooManyLetters.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأحرف كبير جدًا — 3 كحد أقصى\n(القاهرة: 3 أحرف، الجيزة: حرفان، وهكذا)'**
  String get plateTooManyLetters;

  /// No description provided for @plateTooManyDigits.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأرقام كبير جدًا — 4 كحد أقصى\n(مثال: 2594 أو ٢٥٩٤)'**
  String get plateTooManyDigits;

  /// No description provided for @plateDigitsOnly.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تكون الأرقام خانات فقط (0–9 أو ٠–٩)'**
  String get plateDigitsOnly;

  /// No description provided for @vehiclePhotoLabel.
  ///
  /// In ar, this message translates to:
  /// **'صورة السيارة'**
  String get vehiclePhotoLabel;

  /// No description provided for @vehiclePhotoHint.
  ///
  /// In ar, this message translates to:
  /// **'اختياري. أضف صورة من جهازك أو الكاميرا.'**
  String get vehiclePhotoHint;

  /// No description provided for @addPhoto.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الصورة'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الصورة'**
  String get removePhoto;

  /// No description provided for @photoSourcePhotos.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من الصور'**
  String get photoSourcePhotos;

  /// No description provided for @photoSourceFiles.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من الملفات'**
  String get photoSourceFiles;

  /// No description provided for @photoSourceCamera.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة'**
  String get photoSourceCamera;

  /// No description provided for @vehiclePhotoPickFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر اختيار الصورة. يرجى تجربة صورة أخرى.'**
  String get vehiclePhotoPickFailed;

  /// No description provided for @selectBrandFirst.
  ///
  /// In ar, this message translates to:
  /// **'اختر الماركة أولًا'**
  String get selectBrandFirst;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل...'**
  String get loading;

  /// No description provided for @selectItem.
  ///
  /// In ar, this message translates to:
  /// **'اختر {item}'**
  String selectItem(Object item);

  /// No description provided for @plateTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع اللوحة'**
  String get plateTypeLabel;

  /// No description provided for @plateTypePrivate.
  ///
  /// In ar, this message translates to:
  /// **'ملاكي'**
  String get plateTypePrivate;

  /// No description provided for @plateTypeTaxi.
  ///
  /// In ar, this message translates to:
  /// **'أجرة'**
  String get plateTypeTaxi;

  /// No description provided for @plateTypeCommercial.
  ///
  /// In ar, this message translates to:
  /// **'نقل تجاري'**
  String get plateTypeCommercial;

  /// No description provided for @plateTypeBus.
  ///
  /// In ar, this message translates to:
  /// **'أتوبيس / حكومي'**
  String get plateTypeBus;

  /// No description provided for @plateTypeTourist.
  ///
  /// In ar, this message translates to:
  /// **'سياحي / ليموزين'**
  String get plateTypeTourist;

  /// No description provided for @plateTypeDiplomatic.
  ///
  /// In ar, this message translates to:
  /// **'دبلوماسي'**
  String get plateTypeDiplomatic;

  /// No description provided for @plateTypeCustoms.
  ///
  /// In ar, this message translates to:
  /// **'جمركي / مؤقت'**
  String get plateTypeCustoms;

  /// No description provided for @plateTypePolice.
  ///
  /// In ar, this message translates to:
  /// **'شرطة'**
  String get plateTypePolice;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// No description provided for @apply.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق'**
  String get apply;

  /// No description provided for @fillVehicleRequiredFields.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال الماركة والموديل والسنة وناقل الحركة'**
  String get fillVehicleRequiredFields;

  /// No description provided for @immutableVehicleFieldsTooltip.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير الماركة والموديل والسنة ورقم اللوحة بعد إضافة المركبة.'**
  String get immutableVehicleFieldsTooltip;

  /// No description provided for @licensePlateLabel.
  ///
  /// In ar, this message translates to:
  /// **'لوحة السيارة'**
  String get licensePlateLabel;

  /// No description provided for @optionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get optionalLabel;

  /// No description provided for @plateFormatHint.
  ///
  /// In ar, this message translates to:
  /// **'الصيغة: 1–3 أحرف + 1–4 أرقام  (مثال: سجط ١٢٣٤)'**
  String get plateFormatHint;

  /// No description provided for @plateSkipHint.
  ///
  /// In ar, this message translates to:
  /// **'اترك الحقلين فارغين لتخطي إضافة لوحة.'**
  String get plateSkipHint;

  /// No description provided for @validPlateFormat.
  ///
  /// In ar, this message translates to:
  /// **'صيغة لوحة صحيحة'**
  String get validPlateFormat;

  /// No description provided for @noMatches.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get noMatches;

  /// No description provided for @plateNumbersHintWord.
  ///
  /// In ar, this message translates to:
  /// **'أرقام'**
  String get plateNumbersHintWord;

  /// No description provided for @plateLettersHintWord.
  ///
  /// In ar, this message translates to:
  /// **'حروف'**
  String get plateLettersHintWord;

  /// No description provided for @yourVehicleFallback.
  ///
  /// In ar, this message translates to:
  /// **'سيارتك'**
  String get yourVehicleFallback;

  /// No description provided for @noVehiclesAddedYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سيارات مضافة بعد.\nأضف سيارتك الأولى لبدء تتبع الصيانة.'**
  String get noVehiclesAddedYet;

  /// No description provided for @setAsPrimary.
  ///
  /// In ar, this message translates to:
  /// **'تعيين كأساسية'**
  String get setAsPrimary;

  /// No description provided for @primaryBadge.
  ///
  /// In ar, this message translates to:
  /// **'أساسية'**
  String get primaryBadge;

  /// No description provided for @vehicleDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل السيارة'**
  String get vehicleDetailsTitle;

  /// No description provided for @deleteVehicleTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف السيارة'**
  String get deleteVehicleTitle;

  /// No description provided for @deleteVehiclePermanentWarning.
  ///
  /// In ar, this message translates to:
  /// **'سيؤدي هذا إلى حذف هذه السيارة وسجلها نهائيًا. لا يمكن التراجع عن هذا الإجراء.'**
  String get deleteVehiclePermanentWarning;

  /// No description provided for @specifications.
  ///
  /// In ar, this message translates to:
  /// **'المواصفات'**
  String get specifications;

  /// No description provided for @addVehicleFirstToSearch.
  ///
  /// In ar, this message translates to:
  /// **'أضف سيارة أولًا للبحث عن ورش.'**
  String get addVehicleFirstToSearch;

  /// No description provided for @allowLocationAccessTitle.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالوصول إلى الموقع؟'**
  String get allowLocationAccessTitle;

  /// No description provided for @allowLocationAccessBody.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بالوصول إلى الموقع لرؤية الورش القريبة منك، مرتبة حسب المسافة.'**
  String get allowLocationAccessBody;

  /// No description provided for @enableLocationToSeeNearby.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الموقع لرؤية الورش القريبة'**
  String get enableLocationToSeeNearby;

  /// No description provided for @notNow.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get notNow;

  /// No description provided for @enableLocationAction.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الموقع'**
  String get enableLocationAction;

  /// No description provided for @locationPermissionRequiredForThis.
  ///
  /// In ar, this message translates to:
  /// **'إذن الموقع مطلوب لهذا'**
  String get locationPermissionRequiredForThis;

  /// No description provided for @findTrustedWorkshopsNearYou.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ورش موثوقة بالقرب منك'**
  String get findTrustedWorkshopsNearYou;

  /// No description provided for @noWorkshopResultsFound.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج.\nجرّب تغيير الفلاتر أو زيادة نطاق البحث.'**
  String get noWorkshopResultsFound;

  /// No description provided for @quickBook.
  ///
  /// In ar, this message translates to:
  /// **'حجز سريع'**
  String get quickBook;

  /// No description provided for @premiumLabel.
  ///
  /// In ar, this message translates to:
  /// **'مميز'**
  String get premiumLabel;

  /// No description provided for @branchSuffix.
  ///
  /// In ar, this message translates to:
  /// **'فرع {branch}'**
  String branchSuffix(String branch);

  /// No description provided for @reviewsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} تقييم'**
  String reviewsCount(int count);

  /// No description provided for @filtersTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفلاتر'**
  String get filtersTitle;

  /// No description provided for @clearAll.
  ///
  /// In ar, this message translates to:
  /// **'مسح الكل'**
  String get clearAll;

  /// No description provided for @filterRatingHigh.
  ///
  /// In ar, this message translates to:
  /// **'تقييم 4.5+'**
  String get filterRatingHigh;

  /// No description provided for @filterOpenNow.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح الآن'**
  String get filterOpenNow;

  /// No description provided for @filterWithin5km.
  ///
  /// In ar, this message translates to:
  /// **'خلال 5 كم'**
  String get filterWithin5km;

  /// No description provided for @filterFavoritesOnly.
  ///
  /// In ar, this message translates to:
  /// **'المفضلة فقط'**
  String get filterFavoritesOnly;

  /// No description provided for @workshopFallbackTitle.
  ///
  /// In ar, this message translates to:
  /// **'الورشة'**
  String get workshopFallbackTitle;

  /// No description provided for @workingHoursLabel.
  ///
  /// In ar, this message translates to:
  /// **'ساعات العمل'**
  String get workingHoursLabel;

  /// No description provided for @reviewsLabel.
  ///
  /// In ar, this message translates to:
  /// **'التقييمات'**
  String get reviewsLabel;

  /// No description provided for @promotionsOffersLabel.
  ///
  /// In ar, this message translates to:
  /// **'العروض والخصومات'**
  String get promotionsOffersLabel;

  /// No description provided for @validUntilDate.
  ///
  /// In ar, this message translates to:
  /// **'صالح حتى {date}'**
  String validUntilDate(String date);

  /// No description provided for @callLabel.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get callLabel;

  /// No description provided for @directionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاهات'**
  String get directionsLabel;

  /// No description provided for @unableToPlaceCall.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إجراء مكالمة من هذا الجهاز.'**
  String get unableToPlaceCall;

  /// No description provided for @aboutLabel.
  ///
  /// In ar, this message translates to:
  /// **'نبذة'**
  String get aboutLabel;

  /// No description provided for @noReviewsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تقييمات بعد. كن أول من يحجز ويقيّم هذه الورشة.'**
  String get noReviewsYet;

  /// No description provided for @andMoreReviews.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{وتقييم واحد آخر} other{و{count} تقييمات أخرى}}'**
  String andMoreReviews(int count);

  /// No description provided for @customerFallback.
  ///
  /// In ar, this message translates to:
  /// **'عميل'**
  String get customerFallback;

  /// No description provided for @ratingReviewsSummary.
  ///
  /// In ar, this message translates to:
  /// **'{rating} ({count} تقييم)'**
  String ratingReviewsSummary(String rating, int count);

  /// No description provided for @dayPrefix.
  ///
  /// In ar, this message translates to:
  /// **'يوم {day}'**
  String dayPrefix(int day);

  /// No description provided for @yourFleetLabel.
  ///
  /// In ar, this message translates to:
  /// **'أسطولك'**
  String get yourFleetLabel;

  /// No description provided for @upcomingLabel.
  ///
  /// In ar, this message translates to:
  /// **'القادمة'**
  String get upcomingLabel;

  /// No description provided for @dashboardPromotionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'العروض والخصومات'**
  String get dashboardPromotionsLabel;

  /// No description provided for @featuredWorkshopLabel.
  ///
  /// In ar, this message translates to:
  /// **'ورشة مميزة'**
  String get featuredWorkshopLabel;

  /// No description provided for @greetingMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير،'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In ar, this message translates to:
  /// **'مساء الخير،'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساء الخير،'**
  String get greetingEvening;

  /// No description provided for @detailsLabel.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get detailsLabel;

  /// No description provided for @addFirstVehicleTitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف سيارتك الأولى'**
  String get addFirstVehicleTitle;

  /// No description provided for @addFirstVehicleSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'احتفظ بسجل الصيانة والحجوزات والتذكيرات في مكان واحد.'**
  String get addFirstVehicleSubtitle;

  /// No description provided for @workshopServiceFallback.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الورشة'**
  String get workshopServiceFallback;

  /// No description provided for @cancelBookingTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحجز'**
  String get cancelBookingTitle;

  /// No description provided for @cancelBookingWarning.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من إلغاء هذا الحجز؟ لا يمكن التراجع عن هذا الإجراء.'**
  String get cancelBookingWarning;

  /// No description provided for @keepLabel.
  ///
  /// In ar, this message translates to:
  /// **'احتفظ به'**
  String get keepLabel;

  /// No description provided for @dateAtTime.
  ///
  /// In ar, this message translates to:
  /// **'{date} الساعة {time}'**
  String dateAtTime(String date, String time);

  /// No description provided for @noUpcomingBookingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حجوزات قادمة'**
  String get noUpcomingBookingsTitle;

  /// No description provided for @findWorkshopToGetStarted.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ورشة للبدء.'**
  String get findWorkshopToGetStarted;

  /// No description provided for @offerLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض'**
  String get offerLabel;

  /// No description provided for @goToWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'الذهاب إلى الورشة'**
  String get goToWorkshop;

  /// No description provided for @warshaNewsLabel.
  ///
  /// In ar, this message translates to:
  /// **'أخبار ورشة'**
  String get warshaNewsLabel;

  /// No description provided for @accountLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get accountLabel;

  /// No description provided for @billingLabel.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير'**
  String get billingLabel;

  /// No description provided for @mySubscription.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكي'**
  String get mySubscription;

  /// No description provided for @preferencesLabel.
  ///
  /// In ar, this message translates to:
  /// **'التفضيلات'**
  String get preferencesLabel;

  /// No description provided for @supportLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get supportLabel;

  /// No description provided for @contactUs.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا'**
  String get contactUs;

  /// No description provided for @myTickets.
  ///
  /// In ar, this message translates to:
  /// **'تذاكري'**
  String get myTickets;

  /// No description provided for @legalLabel.
  ///
  /// In ar, this message translates to:
  /// **'قانوني'**
  String get legalLabel;

  /// No description provided for @appVersionLabel.
  ///
  /// In ar, this message translates to:
  /// **'ورشة v1.0.0'**
  String get appVersionLabel;

  /// No description provided for @signOutTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOutTitle;

  /// No description provided for @signOutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد أنك تريد تسجيل الخروج من حسابك؟'**
  String get signOutConfirm;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الملف الشخصي بنجاح'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @profilePhotoLabel.
  ///
  /// In ar, this message translates to:
  /// **'صورة الملف الشخصي'**
  String get profilePhotoLabel;

  /// No description provided for @nameRequired.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مطلوب'**
  String get nameRequired;

  /// No description provided for @emailCannotBeChanged.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير البريد الإلكتروني.'**
  String get emailCannotBeChanged;

  /// No description provided for @phoneCannotBeChanged.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير رقم الهاتف.'**
  String get phoneCannotBeChanged;

  /// No description provided for @keepAccountSecure.
  ///
  /// In ar, this message translates to:
  /// **'حافظ على أمان حسابك'**
  String get keepAccountSecure;

  /// No description provided for @newPasswordDividerLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة مرور جديدة'**
  String get newPasswordDividerLabel;

  /// No description provided for @newPasswordMustDiffer.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تكون كلمة المرور الجديدة مختلفة عن كلمة المرور الحالية.'**
  String get newPasswordMustDiffer;

  /// No description provided for @cancelBookingSimpleWarning.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من إلغاء هذا الحجز؟'**
  String get cancelBookingSimpleWarning;

  /// No description provided for @ratingPoor.
  ///
  /// In ar, this message translates to:
  /// **'ضعيف'**
  String get ratingPoor;

  /// No description provided for @ratingFair.
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get ratingFair;

  /// No description provided for @ratingGood.
  ///
  /// In ar, this message translates to:
  /// **'جيد'**
  String get ratingGood;

  /// No description provided for @ratingVeryGood.
  ///
  /// In ar, this message translates to:
  /// **'جيد جدًا'**
  String get ratingVeryGood;

  /// No description provided for @ratingExcellent.
  ///
  /// In ar, this message translates to:
  /// **'ممتاز!'**
  String get ratingExcellent;

  /// No description provided for @jobInfoLabel.
  ///
  /// In ar, this message translates to:
  /// **'معلومات العمل'**
  String get jobInfoLabel;

  /// No description provided for @startedLabel.
  ///
  /// In ar, this message translates to:
  /// **'بدأ في'**
  String get startedLabel;

  /// No description provided for @notesLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get notesLabel;

  /// No description provided for @addVehicleFirstToBook.
  ///
  /// In ar, this message translates to:
  /// **'أضف مركبة أولاً لحجز خدمة.'**
  String get addVehicleFirstToBook;

  /// No description provided for @currentMileageLabel.
  ///
  /// In ar, this message translates to:
  /// **'المسافة المقطوعة الحالية'**
  String get currentMileageLabel;

  /// No description provided for @currentMileageHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 45000'**
  String get currentMileageHint;

  /// No description provided for @pleaseSelectVehicle.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء اختيار مركبة.'**
  String get pleaseSelectVehicle;

  /// No description provided for @pleaseSelectService.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء اختيار خدمة.'**
  String get pleaseSelectService;

  /// No description provided for @pleaseEnterCurrentMileage.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء إدخال المسافة المقطوعة الحالية للمركبة.'**
  String get pleaseEnterCurrentMileage;

  /// No description provided for @pleaseChooseWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء اختيار ورشة.'**
  String get pleaseChooseWorkshop;

  /// No description provided for @sectionVehicleService.
  ///
  /// In ar, this message translates to:
  /// **'المركبة والخدمة'**
  String get sectionVehicleService;

  /// No description provided for @sectionWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'الورشة'**
  String get sectionWorkshop;

  /// No description provided for @sectionSchedule.
  ///
  /// In ar, this message translates to:
  /// **'الموعد'**
  String get sectionSchedule;

  /// No description provided for @sectionNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get sectionNotes;

  /// No description provided for @preparingYourBooking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز حجزك'**
  String get preparingYourBooking;

  /// No description provided for @contactingTheWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التواصل مع الورشة'**
  String get contactingTheWorkshop;

  /// No description provided for @schedulingYourAppointment.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ جدولة موعدك'**
  String get schedulingYourAppointment;

  /// No description provided for @confirmingYourBooking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تأكيد حجزك'**
  String get confirmingYourBooking;

  /// No description provided for @failedToUpdateMileage.
  ///
  /// In ar, this message translates to:
  /// **'فشل تحديث المسافة المقطوعة للمركبة. حاول مرة أخرى.'**
  String get failedToUpdateMileage;

  /// No description provided for @shareVehicleIntro.
  ///
  /// In ar, this message translates to:
  /// **'شاهد مركبتي على ورشة:'**
  String get shareVehicleIntro;

  /// No description provided for @sharePromoIntro.
  ///
  /// In ar, this message translates to:
  /// **'شاهد هذا العرض على ورشة:'**
  String get sharePromoIntro;

  /// No description provided for @shareWorkshopIntro.
  ///
  /// In ar, this message translates to:
  /// **'شاهد هذه الورشة على ورشة:'**
  String get shareWorkshopIntro;

  /// No description provided for @selectServiceCategory.
  ///
  /// In ar, this message translates to:
  /// **'اختر فئة الخدمة'**
  String get selectServiceCategory;

  /// No description provided for @pleaseSelectServiceCategory.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء اختيار فئة الخدمة.'**
  String get pleaseSelectServiceCategory;

  /// No description provided for @bookings.
  ///
  /// In ar, this message translates to:
  /// **'الحجوزات'**
  String get bookings;

  /// No description provided for @vehicles.
  ///
  /// In ar, this message translates to:
  /// **'السيارات'**
  String get vehicles;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @manageInSystemSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإدارة من إعدادات النظام'**
  String get manageInSystemSettings;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get account;

  /// No description provided for @goPro.
  ///
  /// In ar, this message translates to:
  /// **'اشترك في بريميوم'**
  String get goPro;

  /// No description provided for @goProSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'افتح وصولاً غير محدود لكل المميزات'**
  String get goProSubtitle;

  /// No description provided for @chooseYourPlan.
  ///
  /// In ar, this message translates to:
  /// **'اختر باقتك'**
  String get chooseYourPlan;

  /// No description provided for @unlockEverything.
  ///
  /// In ar, this message translates to:
  /// **'افتح كل ما تقدمه ورشة'**
  String get unlockEverything;

  /// No description provided for @monthly.
  ///
  /// In ar, this message translates to:
  /// **'شهري'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In ar, this message translates to:
  /// **'سنوي'**
  String get yearly;

  /// No description provided for @bestValue.
  ///
  /// In ar, this message translates to:
  /// **'الأفضل قيمة'**
  String get bestValue;

  /// No description provided for @perMonth.
  ///
  /// In ar, this message translates to:
  /// **'/شهر'**
  String get perMonth;

  /// No description provided for @perYear.
  ///
  /// In ar, this message translates to:
  /// **'/سنة'**
  String get perYear;

  /// No description provided for @continueLabel.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueLabel;

  /// No description provided for @processing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ المعالجة…'**
  String get processing;

  /// No description provided for @noPlanAvailable.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد باقة متاحة حالياً.'**
  String get noPlanAvailable;

  /// No description provided for @alreadyOnPlan.
  ///
  /// In ar, this message translates to:
  /// **'أنت مشترك بالفعل في باقة {plan}.'**
  String alreadyOnPlan(String plan);

  /// No description provided for @yearlySavings.
  ///
  /// In ar, this message translates to:
  /// **'فقط {price} ج.م/شهر — وفّر {percent}%'**
  String yearlySavings(String price, String percent);

  /// No description provided for @subscriptionDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الاشتراك'**
  String get subscriptionDetails;

  /// No description provided for @managePlan.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الباقة'**
  String get managePlan;

  /// No description provided for @nextBilling.
  ///
  /// In ar, this message translates to:
  /// **'الفوترة القادمة'**
  String get nextBilling;

  /// No description provided for @remainingAiMessages.
  ///
  /// In ar, this message translates to:
  /// **'الرسائل المتبقية للمساعد الذكي'**
  String get remainingAiMessages;

  /// No description provided for @aiDailyLimitReached.
  ///
  /// In ar, this message translates to:
  /// **'تم الوصول للحد اليومي لرسائل المساعد الذكي (متبقي {count}). قم بالترقية إلى الباقة المميزة للوصول غير المحدود.'**
  String aiDailyLimitReached(int count);

  /// No description provided for @planSuffix.
  ///
  /// In ar, this message translates to:
  /// **'باقة {tier}'**
  String planSuffix(String tier);

  /// No description provided for @noTicketsYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تقم بإرسال أي تذاكر بعد.'**
  String get noTicketsYet;

  /// No description provided for @categoryGeneral.
  ///
  /// In ar, this message translates to:
  /// **'عام'**
  String get categoryGeneral;

  /// No description provided for @categoryBug.
  ///
  /// In ar, this message translates to:
  /// **'الإبلاغ عن مشكلة'**
  String get categoryBug;

  /// No description provided for @categoryBilling.
  ///
  /// In ar, this message translates to:
  /// **'الفوترة'**
  String get categoryBilling;

  /// No description provided for @categoryComplaint.
  ///
  /// In ar, this message translates to:
  /// **'شكوى'**
  String get categoryComplaint;

  /// No description provided for @howCanWeHelp.
  ///
  /// In ar, this message translates to:
  /// **'كيف يمكننا مساعدتك؟'**
  String get howCanWeHelp;

  /// No description provided for @subject.
  ///
  /// In ar, this message translates to:
  /// **'الموضوع'**
  String get subject;

  /// No description provided for @subjectRequired.
  ///
  /// In ar, this message translates to:
  /// **'الموضوع مطلوب'**
  String get subjectRequired;

  /// No description provided for @messageRequired.
  ///
  /// In ar, this message translates to:
  /// **'الرسالة مطلوبة'**
  String get messageRequired;

  /// No description provided for @ticketSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال تذكرتك.'**
  String get ticketSubmitted;

  /// No description provided for @recommendedForService.
  ///
  /// In ar, this message translates to:
  /// **'موصى بها لـ \"{service}\"'**
  String recommendedForService(String service);

  /// No description provided for @settingsAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get settingsAccount;

  /// No description provided for @settingsServices.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get settingsServices;

  /// No description provided for @settingsPreferences.
  ///
  /// In ar, this message translates to:
  /// **'التفضيلات'**
  String get settingsPreferences;

  /// No description provided for @settingsSupport.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get settingsSupport;

  /// No description provided for @settingsLegal.
  ///
  /// In ar, this message translates to:
  /// **'قانوني'**
  String get settingsLegal;

  /// No description provided for @ticketDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل التذكرة'**
  String get ticketDetails;

  /// No description provided for @yourRequest.
  ///
  /// In ar, this message translates to:
  /// **'طلبك'**
  String get yourRequest;

  /// No description provided for @supportResponse.
  ///
  /// In ar, this message translates to:
  /// **'رد الدعم'**
  String get supportResponse;

  /// No description provided for @underReview.
  ///
  /// In ar, this message translates to:
  /// **'نحن نراجع طلبك.'**
  String get underReview;

  /// No description provided for @wasThisSolved.
  ///
  /// In ar, this message translates to:
  /// **'هل تم حل المشكلة؟'**
  String get wasThisSolved;

  /// No description provided for @yes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get no;

  /// No description provided for @rateSupportExperience.
  ///
  /// In ar, this message translates to:
  /// **'قيّم تجربة الدعم'**
  String get rateSupportExperience;

  /// No description provided for @whatStillNeedsHelp.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي ما زال يحتاج إلى مساعدة؟'**
  String get whatStillNeedsHelp;

  /// No description provided for @sendFeedback.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الملاحظات'**
  String get sendFeedback;

  /// No description provided for @unlimited.
  ///
  /// In ar, this message translates to:
  /// **'غير محدود'**
  String get unlimited;

  /// No description provided for @aiMessagesLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count} رسائل متبقية'**
  String aiMessagesLeft(int count);

  /// No description provided for @thinkingCheckingBasics.
  ///
  /// In ar, this message translates to:
  /// **'أراجع المعلومات الأساسية…'**
  String get thinkingCheckingBasics;

  /// No description provided for @thinkingSimpleSteps.
  ///
  /// In ar, this message translates to:
  /// **'أبسطها لك في خطوات…'**
  String get thinkingSimpleSteps;

  /// No description provided for @thinkingSafestCheck.
  ///
  /// In ar, this message translates to:
  /// **'أبحث عن أكثر فحص آمن…'**
  String get thinkingSafestCheck;

  /// No description provided for @sources.
  ///
  /// In ar, this message translates to:
  /// **'المصادر'**
  String get sources;

  /// No description provided for @openSource.
  ///
  /// In ar, this message translates to:
  /// **'فتح المصدر: {title}'**
  String openSource(String title);

  /// No description provided for @accountClosureNotice.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إغلاق حسابك فوراً وتسجيل خروجك. لن تتمكن من تسجيل الدخول مرة أخرى. سيحتفظ المسؤولون المعتمدون بملفك وسجل نشاطك؛ هذا إغلاق للحساب وليس محوًا للبيانات الشخصية.'**
  String get accountClosureNotice;

  /// No description provided for @confirmAccountClosure.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق الحساب الآن'**
  String get confirmAccountClosure;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return SAr();
    case 'en':
      return SEn();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
