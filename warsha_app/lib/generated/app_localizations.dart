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

  /// No description provided for @fuelType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الوقود'**
  String get fuelType;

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
