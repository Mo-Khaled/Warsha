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

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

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
