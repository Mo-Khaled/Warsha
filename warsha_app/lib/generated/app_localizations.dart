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
/// To configure the locales supported by your app, youâ€™ll need to edit this
/// file.
///
/// First, open your projectâ€™s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// projectâ€™s Runner folder.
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
  /// **'ÙˆØ±Ø´Ø©'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„'**
  String get login;

  /// No description provided for @register.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ù†Ø´Ø§Ø¡ Ø­Ø³Ø§Ø¨'**
  String get register;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø§Ø³Ù… Ø§Ù„ÙƒØ§Ù…Ù„'**
  String get fullName;

  /// No description provided for @customer.
  ///
  /// In ar, this message translates to:
  /// **'Ø¹Ù…ÙŠÙ„'**
  String get customer;

  /// No description provided for @workshopOwner.
  ///
  /// In ar, this message translates to:
  /// **'ØµØ§Ø­Ø¨ ÙˆØ±Ø´Ø©'**
  String get workshopOwner;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø±Ø­Ø¨Ø§ Ø¨Ùƒ ÙÙŠ ÙˆØ±Ø´Ø©'**
  String get welcome;

  /// No description provided for @onboardingTitle1.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¨Ø­Ø« Ø¹Ù† ÙˆØ±Ø´Ø©'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¨Ø­Ø« Ø¹Ù† Ø£ÙØ¶Ù„ Ø§Ù„ÙˆØ±Ø´ Ø§Ù„Ù‚Ø±ÙŠØ¨Ø© Ù…Ù†Ùƒ'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø­Ø¬Ø² Ù…ÙˆØ¹Ø¯Ùƒ'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø­Ø¬Ø² Ù…ÙˆØ¹Ø¯ ØµÙŠØ§Ù†Ø© Ø³ÙŠØ§Ø±ØªÙƒ Ø¨Ø³Ù‡ÙˆÙ„Ø©'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ§Ø¨Ø¹ Ø­Ø§Ù„Ø© Ø³ÙŠØ§Ø±ØªÙƒ'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ§Ø¨Ø¹ Ø­Ø§Ù„Ø© ØµÙŠØ§Ù†Ø© Ø³ÙŠØ§Ø±ØªÙƒ Ù„Ø­Ø¸Ø© Ø¨Ù„Ø­Ø¸Ø©'**
  String get onboardingDesc3;

  /// No description provided for @getStarted.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¨Ø¯Ø£ Ø§Ù„Ø¢Ù†'**
  String get getStarted;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ØªØ§Ù„ÙŠ'**
  String get next;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø¯ÙŠÙƒ Ø­Ø³Ø§Ø¨ Ø¨Ø§Ù„ÙØ¹Ù„ØŸ'**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'Ù„ÙŠØ³ Ù„Ø¯ÙŠÙƒ Ø­Ø³Ø§Ø¨ØŸ'**
  String get dontHaveAccount;

  /// No description provided for @registerAs.
  ///
  /// In ar, this message translates to:
  /// **'Ø³Ø¬Ù„ ÙƒÙ€'**
  String get registerAs;

  /// No description provided for @myVehicles.
  ///
  /// In ar, this message translates to:
  /// **'Ø³ÙŠØ§Ø±Ø§ØªÙŠ'**
  String get myVehicles;

  /// No description provided for @addVehicle.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¶Ø§ÙØ© Ø³ÙŠØ§Ø±Ø©'**
  String get addVehicle;

  /// No description provided for @editVehicle.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ¹Ø¯ÙŠÙ„ Ø§Ù„Ø³ÙŠØ§Ø±Ø©'**
  String get editVehicle;

  /// No description provided for @brand.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù…Ø§Ø±ÙƒØ©'**
  String get brand;

  /// No description provided for @model.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù…ÙˆØ¯ÙŠÙ„'**
  String get model;

  /// No description provided for @year.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø³Ù†Ø©'**
  String get year;

  /// No description provided for @plateNumber.
  ///
  /// In ar, this message translates to:
  /// **'Ø±Ù‚Ù… Ø§Ù„Ù„ÙˆØ­Ø©'**
  String get plateNumber;

  /// No description provided for @mileage.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù…Ø³Ø§ÙØ© Ø§Ù„Ù…Ù‚Ø·ÙˆØ¹Ø©'**
  String get mileage;

  /// No description provided for @color.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù„ÙˆÙ†'**
  String get color;

  /// No description provided for @transmissionType.
  ///
  /// In ar, this message translates to:
  /// **'Ù†Ø§Ù‚Ù„ Ø§Ù„Ø­Ø±ÙƒØ©'**
  String get transmissionType;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'Ø¨Ø­Ø«'**
  String get search;

  /// No description provided for @searchWorkshops.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¨Ø­Ø« Ø¹Ù† ÙˆØ±Ø´Ø©'**
  String get searchWorkshops;

  /// No description provided for @nearby.
  ///
  /// In ar, this message translates to:
  /// **'ÙˆØ±Ø´ Ù‚Ø±ÙŠØ¨Ø©'**
  String get nearby;

  /// No description provided for @nearbyWorkshops.
  ///
  /// In ar, this message translates to:
  /// **'ÙˆØ±Ø´ Ù‚Ø±ÙŠØ¨Ø© Ù…Ù†Ùƒ'**
  String get nearbyWorkshops;

  /// No description provided for @bookNow.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø­Ø¬Ø² Ø§Ù„Ø¢Ù†'**
  String get bookNow;

  /// No description provided for @myBookings.
  ///
  /// In ar, this message translates to:
  /// **'Ø­Ø¬ÙˆØ²Ø§ØªÙŠ'**
  String get myBookings;

  /// No description provided for @bookingRequests.
  ///
  /// In ar, this message translates to:
  /// **'Ø·Ù„Ø¨Ø§Øª Ø§Ù„Ø­Ø¬Ø²'**
  String get bookingRequests;

  /// No description provided for @createBooking.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ù†Ø´Ø§Ø¡ Ø­Ø¬Ø²'**
  String get createBooking;

  /// No description provided for @selectVehicle.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø®ØªØ± Ø§Ù„Ø³ÙŠØ§Ø±Ø©'**
  String get selectVehicle;

  /// No description provided for @selectService.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø®ØªØ± Ø§Ù„Ø®Ø¯Ù…Ø©'**
  String get selectService;

  /// No description provided for @selectDate.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø®ØªØ± Ø§Ù„ØªØ§Ø±ÙŠØ®'**
  String get selectDate;

  /// No description provided for @selectTime.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø®ØªØ± Ø§Ù„ÙˆÙ‚Øª'**
  String get selectTime;

  /// No description provided for @notes.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ù„Ø§Ø­Ø¸Ø§Øª'**
  String get notes;

  /// No description provided for @pending.
  ///
  /// In ar, this message translates to:
  /// **'Ù‚ÙŠØ¯ Ø§Ù„Ø§Ù†ØªØ¸Ø§Ø±'**
  String get pending;

  /// No description provided for @confirmed.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø¤ÙƒØ¯'**
  String get confirmed;

  /// No description provided for @cancelled.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ù„ØºÙŠ'**
  String get cancelled;

  /// No description provided for @completed.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ÙƒØªÙ…Ù„'**
  String get completed;

  /// No description provided for @rejected.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø±ÙÙˆØ¶'**
  String get rejected;

  /// No description provided for @waiting.
  ///
  /// In ar, this message translates to:
  /// **'ÙÙŠ Ø§Ù„Ø§Ù†ØªØ¸Ø§Ø±'**
  String get waiting;

  /// No description provided for @inProgress.
  ///
  /// In ar, this message translates to:
  /// **'Ù‚ÙŠØ¯ Ø§Ù„ØªÙ†ÙÙŠØ°'**
  String get inProgress;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø¥Ø´Ø¹Ø§Ø±Ø§Øª'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ­Ø¯ÙŠØ¯ Ø§Ù„ÙƒÙ„ ÙƒÙ…Ù‚Ø±ÙˆØ¡'**
  String get markAllRead;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù…Ù„Ù Ø§Ù„Ø´Ø®ØµÙŠ'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ¹Ø¯ÙŠÙ„ Ø§Ù„Ù…Ù„Ù Ø§Ù„Ø´Ø®ØµÙŠ'**
  String get editProfile;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'ØªØºÙŠÙŠØ± ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In ar, this message translates to:
  /// **'ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ± Ø§Ù„Ø­Ø§Ù„ÙŠØ©'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In ar, this message translates to:
  /// **'ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ± Ø§Ù„Ø¬Ø¯ÙŠØ¯Ø©'**
  String get newPassword;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø®Ø±ÙˆØ¬'**
  String get logout;

  /// No description provided for @logoutAll.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø®Ø±ÙˆØ¬ Ù…Ù† Ø¬Ù…ÙŠØ¹ Ø§Ù„Ø£Ø¬Ù‡Ø²Ø©'**
  String get logoutAll;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'Ø­Ø°Ù Ø§Ù„Ø­Ø³Ø§Ø¨'**
  String get deleteAccount;

  /// No description provided for @aiAssistant.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù…Ø³Ø§Ø¹Ø¯ Ø§Ù„Ø°ÙƒÙŠ'**
  String get aiAssistant;

  /// No description provided for @askAboutYourCar.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø³Ø£Ù„ Ø¹Ù† Ø³ÙŠØ§Ø±ØªÙƒ'**
  String get askAboutYourCar;

  /// No description provided for @typeYourQuestion.
  ///
  /// In ar, this message translates to:
  /// **'Ø§ÙƒØªØ¨ Ø³Ø¤Ø§Ù„Ùƒ...'**
  String get typeYourQuestion;

  /// No description provided for @reviews.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ØªÙ‚ÙŠÙŠÙ…Ø§Øª'**
  String get reviews;

  /// No description provided for @myReviews.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ‚ÙŠÙŠÙ…Ø§ØªÙŠ'**
  String get myReviews;

  /// No description provided for @writeReview.
  ///
  /// In ar, this message translates to:
  /// **'Ø§ÙƒØªØ¨ ØªÙ‚ÙŠÙŠÙ…'**
  String get writeReview;

  /// No description provided for @replyToReview.
  ///
  /// In ar, this message translates to:
  /// **'Ø±Ø¯ Ø¹Ù„Ù‰ Ø§Ù„ØªÙ‚ÙŠÙŠÙ…'**
  String get replyToReview;

  /// No description provided for @rating.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ØªÙ‚ÙŠÙŠÙ…'**
  String get rating;

  /// No description provided for @comment.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ¹Ù„ÙŠÙ‚'**
  String get comment;

  /// No description provided for @jobs.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø£Ø¹Ù…Ø§Ù„'**
  String get jobs;

  /// No description provided for @myJobs.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø¹Ù…Ø§Ù„ÙŠ'**
  String get myJobs;

  /// No description provided for @workshopJobs.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø¹Ù…Ø§Ù„ Ø§Ù„ÙˆØ±Ø´Ø©'**
  String get workshopJobs;

  /// No description provided for @updateStatus.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ­Ø¯ÙŠØ« Ø§Ù„Ø­Ø§Ù„Ø©'**
  String get updateStatus;

  /// No description provided for @addNote.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¶Ø§ÙØ© Ù…Ù„Ø§Ø­Ø¸Ø©'**
  String get addNote;

  /// No description provided for @dashboard.
  ///
  /// In ar, this message translates to:
  /// **'Ù„ÙˆØ­Ø© Ø§Ù„ØªØ­ÙƒÙ…'**
  String get dashboard;

  /// No description provided for @totalVehicles.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¬Ù…Ø§Ù„ÙŠ Ø§Ù„Ø³ÙŠØ§Ø±Ø§Øª'**
  String get totalVehicles;

  /// No description provided for @upcomingBookings.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø­Ø¬ÙˆØ²Ø§Øª Ø§Ù„Ù‚Ø§Ø¯Ù…Ø©'**
  String get upcomingBookings;

  /// No description provided for @unreadNotifications.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø´Ø¹Ø§Ø±Ø§Øª ØºÙŠØ± Ù…Ù‚Ø±ÙˆØ¡Ø©'**
  String get unreadNotifications;

  /// No description provided for @serviceReminders.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ°ÙƒÙŠØ±Ø§Øª Ø§Ù„ØµÙŠØ§Ù†Ø©'**
  String get serviceReminders;

  /// No description provided for @todaysBookings.
  ///
  /// In ar, this message translates to:
  /// **'Ø­Ø¬ÙˆØ²Ø§Øª Ø§Ù„ÙŠÙˆÙ…'**
  String get todaysBookings;

  /// No description provided for @activeJobs.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø¹Ù…Ø§Ù„ Ù†Ø´Ø·Ø©'**
  String get activeJobs;

  /// No description provided for @totalCustomers.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¬Ù…Ø§Ù„ÙŠ Ø§Ù„Ø¹Ù…Ù„Ø§Ø¡'**
  String get totalCustomers;

  /// No description provided for @averageRating.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ØªÙˆØ³Ø· Ø§Ù„ØªÙ‚ÙŠÙŠÙ…'**
  String get averageRating;

  /// No description provided for @recentReviews.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø­Ø¯Ø« Ø§Ù„ØªÙ‚ÙŠÙŠÙ…Ø§Øª'**
  String get recentReviews;

  /// No description provided for @myWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'ÙˆØ±Ø´ØªÙŠ'**
  String get myWorkshop;

  /// No description provided for @createWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ù†Ø´Ø§Ø¡ ÙˆØ±Ø´Ø©'**
  String get createWorkshop;

  /// No description provided for @editWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ¹Ø¯ÙŠÙ„ Ø§Ù„ÙˆØ±Ø´Ø©'**
  String get editWorkshop;

  /// No description provided for @workshopName.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø³Ù… Ø§Ù„ÙˆØ±Ø´Ø©'**
  String get workshopName;

  /// No description provided for @workshopDescription.
  ///
  /// In ar, this message translates to:
  /// **'ÙˆØµÙ Ø§Ù„ÙˆØ±Ø´Ø©'**
  String get workshopDescription;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'Ø±Ù‚Ù… Ø§Ù„Ù‡Ø§ØªÙ'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø¹Ù†ÙˆØ§Ù†'**
  String get address;

  /// No description provided for @services.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø®Ø¯Ù…Ø§Øª'**
  String get services;

  /// No description provided for @selectAtLeastOneService.
  ///
  /// In ar, this message translates to:
  /// **'ÙŠØ±Ø¬Ù‰ Ø§Ø®ØªÙŠØ§Ø± Ø®Ø¯Ù…Ø© ÙˆØ§Ø­Ø¯Ø© Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„'**
  String get selectAtLeastOneService;

  /// No description provided for @selectAtLeastOneBrand.
  ///
  /// In ar, this message translates to:
  /// **'ÙŠØ±Ø¬Ù‰ Ø§Ø®ØªÙŠØ§Ø± Ù…Ø§Ø±ÙƒØ© ÙˆØ§Ø­Ø¯Ø© Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„ØŒ Ø£Ùˆ ØªØ­Ø¯ÙŠØ¯ Ø£Ù† Ù‡Ø°Ù‡ Ø§Ù„ÙˆØ±Ø´Ø© ØªØ¹Ù…Ù„ Ù…Ø¹ Ø¬Ù…ÙŠØ¹ Ø§Ù„Ù…Ø§Ø±ÙƒØ§Øª'**
  String get selectAtLeastOneBrand;

  /// No description provided for @searchServices.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¨Ø­Ø« Ø¹Ù† Ø§Ù„Ø®Ø¯Ù…Ø§Øª'**
  String get searchServices;

  /// No description provided for @servicesSelectedCount.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø§Ø®ØªÙŠØ§Ø± {count}'**
  String servicesSelectedCount(int count);

  /// No description provided for @clearSelection.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø³Ø­'**
  String get clearSelection;

  /// No description provided for @noServicesFound.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ù… ÙŠØªÙ… Ø§Ù„Ø¹Ø«ÙˆØ± Ø¹Ù„Ù‰ Ø®Ø¯Ù…Ø§Øª'**
  String get noServicesFound;

  /// No description provided for @tryDifferentSearchTerm.
  ///
  /// In ar, this message translates to:
  /// **'Ø¬Ø±Ù‘Ø¨ ÙƒÙ„Ù…Ø© Ø¨Ø­Ø« Ù…Ø®ØªÙ„ÙØ©'**
  String get tryDifferentSearchTerm;

  /// No description provided for @otherServiceCategory.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø®Ø±Ù‰'**
  String get otherServiceCategory;

  /// No description provided for @photos.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ØµÙˆØ±'**
  String get photos;

  /// No description provided for @pendingApproval.
  ///
  /// In ar, this message translates to:
  /// **'ÙÙŠ Ø§Ù†ØªØ¸Ø§Ø± Ø§Ù„Ù…ÙˆØ§ÙÙ‚Ø©'**
  String get pendingApproval;

  /// No description provided for @approved.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ÙˆØ§ÙÙ‚ Ø¹Ù„ÙŠÙ‡'**
  String get approved;

  /// No description provided for @suspended.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ÙˆÙ‚ÙˆÙ'**
  String get suspended;

  /// No description provided for @noData.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø¨ÙŠØ§Ù†Ø§Øª'**
  String get noData;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¹Ø§Ø¯Ø© Ø§Ù„Ù…Ø­Ø§ÙˆÙ„Ø©'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ù„ØºØ§Ø¡'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ£ÙƒÙŠØ¯'**
  String get confirm;

  /// No description provided for @reject.
  ///
  /// In ar, this message translates to:
  /// **'Ø±ÙØ¶'**
  String get reject;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'Ø­Ø°Ù'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'Ø­ÙØ¸'**
  String get save;

  /// No description provided for @submit.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø±Ø³Ø§Ù„'**
  String get submit;

  /// No description provided for @error.
  ///
  /// In ar, this message translates to:
  /// **'Ø­Ø¯Ø« Ø®Ø·Ø£'**
  String get error;

  /// No description provided for @networkError.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ­Ù‚Ù‚ Ù…Ù† Ø§ØªØµØ§Ù„ Ø§Ù„Ø¥Ù†ØªØ±Ù†Øª'**
  String get networkError;

  /// No description provided for @sessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù†ØªÙ‡Øª Ø§Ù„Ø¬Ù„Ø³Ø©ØŒ ÙŠØ±Ø¬Ù‰ ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„ Ù…Ø±Ø© Ø£Ø®Ø±Ù‰'**
  String get sessionExpired;

  /// No description provided for @unknownError.
  ///
  /// In ar, this message translates to:
  /// **'Ø­Ø¯Ø« Ø®Ø·Ø£ ØºÙŠØ± Ù…ØªÙˆÙ‚Ø¹'**
  String get unknownError;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù„ØºØ©'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø¹Ø±Ø¨ÙŠØ©'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø±Ø¦ÙŠØ³ÙŠØ©'**
  String get home;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ÙƒÙ„'**
  String get all;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'Ø¹Ø±Ø¶ Ø§Ù„ÙƒÙ„'**
  String get viewAll;

  /// No description provided for @bookingCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø¥Ù„ØºØ§Ø¡ Ø§Ù„Ø­Ø¬Ø²'**
  String get bookingCancelled;

  /// No description provided for @bookingConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… ØªØ£ÙƒÙŠØ¯ Ø§Ù„Ø­Ø¬Ø²'**
  String get bookingConfirmed;

  /// No description provided for @bookingRejected.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø±ÙØ¶ Ø§Ù„Ø­Ø¬Ø²'**
  String get bookingRejected;

  /// No description provided for @areYouSure.
  ///
  /// In ar, this message translates to:
  /// **'Ù‡Ù„ Ø£Ù†Øª Ù…ØªØ£ÙƒØ¯ØŸ'**
  String get areYouSure;

  /// No description provided for @deleteVehicleConfirm.
  ///
  /// In ar, this message translates to:
  /// **'Ù‡Ù„ ØªØ±ÙŠØ¯ Ø­Ø°Ù Ù‡Ø°Ù‡ Ø§Ù„Ø³ÙŠØ§Ø±Ø©ØŸ'**
  String get deleteVehicleConfirm;

  /// No description provided for @cancelBookingConfirm.
  ///
  /// In ar, this message translates to:
  /// **'Ù‡Ù„ ØªØ±ÙŠØ¯ Ø¥Ù„ØºØ§Ø¡ Ù‡Ø°Ø§ Ø§Ù„Ø­Ø¬Ø²ØŸ'**
  String get cancelBookingConfirm;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ar, this message translates to:
  /// **'Ù‡Ù„ ØªØ±ÙŠØ¯ Ø­Ø°Ù Ø­Ø³Ø§Ø¨ÙƒØŸ Ù„Ø§ ÙŠÙ…ÙƒÙ† Ø§Ù„ØªØ±Ø§Ø¬Ø¹ Ø¹Ù† Ù‡Ø°Ø§ Ø§Ù„Ø¥Ø¬Ø±Ø§Ø¡.'**
  String get deleteAccountConfirm;

  /// No description provided for @logoutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'Ù‡Ù„ ØªØ±ÙŠØ¯ ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø®Ø±ÙˆØ¬ØŸ'**
  String get logoutConfirm;

  /// No description provided for @km.
  ///
  /// In ar, this message translates to:
  /// **'ÙƒÙ…'**
  String get km;

  /// No description provided for @conversations.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù…Ø­Ø§Ø¯Ø«Ø§Øª'**
  String get conversations;

  /// No description provided for @noConversations.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ù…Ø­Ø§Ø¯Ø«Ø§Øª'**
  String get noConversations;

  /// No description provided for @noVehicles.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø³ÙŠØ§Ø±Ø§Øª'**
  String get noVehicles;

  /// No description provided for @noBookings.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø­Ø¬ÙˆØ²Ø§Øª'**
  String get noBookings;

  /// No description provided for @noJobs.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø£Ø¹Ù…Ø§Ù„'**
  String get noJobs;

  /// No description provided for @noReviews.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ ØªÙ‚ÙŠÙŠÙ…Ø§Øª'**
  String get noReviews;

  /// No description provided for @noNotifications.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø¥Ø´Ø¹Ø§Ø±Ø§Øª'**
  String get noNotifications;

  /// No description provided for @workshopNotApproved.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ÙˆØ±Ø´Ø© ÙÙŠ Ø§Ù†ØªØ¸Ø§Ø± Ø§Ù„Ù…ÙˆØ§ÙÙ‚Ø©'**
  String get workshopNotApproved;

  /// No description provided for @cannotDeleteVehicleWithBookings.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ÙŠÙ…ÙƒÙ† Ø­Ø°Ù Ø³ÙŠØ§Ø±Ø© Ù„Ø¯ÙŠÙ‡Ø§ Ø­Ø¬ÙˆØ²Ø§Øª Ù†Ø´Ø·Ø©'**
  String get cannotDeleteVehicleWithBookings;

  /// No description provided for @open.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ÙØªÙˆØ­'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ØºÙ„Ù‚'**
  String get closed;

  /// No description provided for @toggleOpen.
  ///
  /// In ar, this message translates to:
  /// **'ØªØºÙŠÙŠØ± Ø­Ø§Ù„Ø© Ø§Ù„ÙˆØ±Ø´Ø©'**
  String get toggleOpen;

  /// No description provided for @workingHours.
  ///
  /// In ar, this message translates to:
  /// **'Ø³Ø§Ø¹Ø§Øª Ø§Ù„Ø¹Ù…Ù„'**
  String get workingHours;

  /// No description provided for @setWorkingHours.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ¹ÙŠÙŠÙ† Ø³Ø§Ø¹Ø§Øª Ø§Ù„Ø¹Ù…Ù„'**
  String get setWorkingHours;

  /// No description provided for @openTime.
  ///
  /// In ar, this message translates to:
  /// **'ÙˆÙ‚Øª Ø§Ù„ÙØªØ­'**
  String get openTime;

  /// No description provided for @closeTime.
  ///
  /// In ar, this message translates to:
  /// **'ÙˆÙ‚Øª Ø§Ù„Ø¥ØºÙ„Ø§Ù‚'**
  String get closeTime;

  /// No description provided for @locationUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ¹Ø°Ù‘Ø± ØªØ­Ø¯ÙŠØ¯ Ù…ÙˆÙ‚Ø¹Ùƒ. Ø³ÙŠØªÙ… Ø¥Ù†Ø´Ø§Ø¡ Ø§Ù„ÙˆØ±Ø´Ø© Ø¨Ø¯ÙˆÙ† Ø¥Ø­Ø¯Ø§Ø«ÙŠØ§Øª Ø¯Ù‚ÙŠÙ‚Ø© â€” ÙŠÙ…ÙƒÙ†Ùƒ ØªØ­Ø¯ÙŠØ«Ù‡Ø§ Ù„Ø§Ø­Ù‚Ø§Ù‹.'**
  String get locationUnavailable;

  /// No description provided for @updateLocation.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ­Ø¯ÙŠØ« Ø§Ù„Ù…ÙˆÙ‚Ø¹'**
  String get updateLocation;

  /// No description provided for @locationUpdateFailed.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ¹Ø°Ù‘Ø± ØªØ­Ø¯ÙŠØ¯ Ù…ÙˆÙ‚Ø¹Ùƒ. ÙŠØ±Ø¬Ù‰ Ø§Ù„Ù…Ø­Ø§ÙˆÙ„Ø© Ù…Ø±Ø© Ø£Ø®Ø±Ù‰.'**
  String get locationUpdateFailed;

  /// No description provided for @missingLocationBanner.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø¶Ù Ù…ÙˆÙ‚Ø¹ ÙˆØ±Ø´ØªÙƒ ÙˆØ±Ø§Ø¨Ø· Ø®Ø±Ø§Ø¦Ø· Ø¬ÙˆØ¬Ù„ Ø­ØªÙ‰ ÙŠØªÙ…ÙƒÙ† Ø§Ù„Ø¹Ù…Ù„Ø§Ø¡ Ù…Ù† Ø§Ù„Ø¹Ø«ÙˆØ± Ø¹Ù„ÙŠÙƒ ÙÙŠ Ù†ØªØ§Ø¦Ø¬ \"Ø§Ù„Ù‚Ø±ÙŠØ¨Ø© Ù…Ù†ÙŠ\".'**
  String get missingLocationBanner;

  /// No description provided for @dayClosed.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ØºÙ„Ù‚ ÙÙŠ Ù‡Ø°Ø§ Ø§Ù„ÙŠÙˆÙ…'**
  String get dayClosed;

  /// No description provided for @sunday.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø£Ø­Ø¯'**
  String get sunday;

  /// No description provided for @monday.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø§Ø«Ù†ÙŠÙ†'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø«Ù„Ø§Ø«Ø§Ø¡'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø£Ø±Ø¨Ø¹Ø§Ø¡'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø®Ù…ÙŠØ³'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø¬Ù…Ø¹Ø©'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø³Ø¨Øª'**
  String get saturday;

  /// No description provided for @workshopCurrentlyOpen.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ÙˆØ±Ø´Ø© Ù…ÙØªÙˆØ­Ø© Ø­Ø§Ù„ÙŠØ§Ù‹'**
  String get workshopCurrentlyOpen;

  /// No description provided for @workshopCurrentlyClosed.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ÙˆØ±Ø´Ø© Ù…ØºÙ„Ù‚Ø© Ø­Ø§Ù„ÙŠØ§Ù‹'**
  String get workshopCurrentlyClosed;

  /// No description provided for @goodMorning.
  ///
  /// In ar, this message translates to:
  /// **'ØµØ¨Ø§Ø­ Ø§Ù„Ø®ÙŠØ±ØŒ'**
  String get goodMorning;

  /// No description provided for @quickActions.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¬Ø±Ø§Ø¡Ø§Øª Ø³Ø±ÙŠØ¹Ø©'**
  String get quickActions;

  /// No description provided for @findAWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¨Ø­Ø« Ø¹Ù† ÙˆØ±Ø´Ø©'**
  String get findAWorkshop;

  /// No description provided for @searchOrBrowseNearby.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¨Ø­Ø« Ø£Ùˆ ØªØµÙØ­ Ø§Ù„Ù‚Ø±ÙŠØ¨Ø©'**
  String get searchOrBrowseNearby;

  /// No description provided for @registerNewVehicle.
  ///
  /// In ar, this message translates to:
  /// **'Ø³Ø¬Ù‘Ù„ Ù…Ø±ÙƒØ¨Ø© Ø¬Ø¯ÙŠØ¯Ø©'**
  String get registerNewVehicle;

  /// No description provided for @askAboutYourVehicle.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø³Ø£Ù„ Ø¹Ù† Ù…Ø±ÙƒØ¨ØªÙƒ'**
  String get askAboutYourVehicle;

  /// No description provided for @searchWorkshopsByName.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¨Ø­Ø« Ø¹Ù† ÙˆØ±Ø´Ø© Ø¨Ø§Ù„Ø§Ø³Ù…'**
  String get searchWorkshopsByName;

  /// No description provided for @tapNearbyToFind.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¶ØºØ· Ø§Ù„Ù‚Ø±ÙŠØ¨Ø© Ù„Ù„Ø¨Ø­Ø« Ø¹Ù† ÙˆØ±Ø´ Ø¨Ø§Ù„Ù‚Ø±Ø¨ Ù…Ù†Ùƒ'**
  String get tapNearbyToFind;

  /// No description provided for @workshopsFound.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø§Ù„Ø¹Ø«ÙˆØ± Ø¹Ù„Ù‰ {count} ÙˆØ±Ø´Ø©'**
  String workshopsFound(int count);

  /// No description provided for @searchByName.
  ///
  /// In ar, this message translates to:
  /// **'Ø¨Ø­Ø« Ø¨Ø§Ù„Ø§Ø³Ù…'**
  String get searchByName;

  /// No description provided for @about.
  ///
  /// In ar, this message translates to:
  /// **'Ø¹Ù† Ø§Ù„ÙˆØ±Ø´Ø©'**
  String get about;

  /// No description provided for @bookAService.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø­Ø¬Ø² Ø®Ø¯Ù…Ø©'**
  String get bookAService;

  /// No description provided for @viewOnGoogleMaps.
  ///
  /// In ar, this message translates to:
  /// **'Ø¹Ø±Ø¶ Ø¹Ù„Ù‰ Ø®Ø±Ø§Ø¦Ø· Ø¬ÙˆØ¬Ù„'**
  String get viewOnGoogleMaps;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø°Ù† Ø§Ù„Ù…ÙˆÙ‚Ø¹ Ù…Ø·Ù„ÙˆØ¨ Ù„Ù„Ø¨Ø­Ø« Ø§Ù„Ù‚Ø±ÙŠØ¨'**
  String get locationPermissionRequired;

  /// No description provided for @enableLocationServices.
  ///
  /// In ar, this message translates to:
  /// **'ÙŠØ±Ø¬Ù‰ ØªÙØ¹ÙŠÙ„ Ø®Ø¯Ù…Ø§Øª Ø§Ù„Ù…ÙˆÙ‚Ø¹'**
  String get enableLocationServices;

  /// No description provided for @bookingDetails.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙØ§ØµÙŠÙ„ Ø§Ù„Ø­Ø¬Ø²'**
  String get bookingDetails;

  /// No description provided for @bookingConfirmedTitle.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… ØªØ£ÙƒÙŠØ¯ Ø§Ù„Ø­Ø¬Ø²'**
  String get bookingConfirmedTitle;

  /// No description provided for @backToHome.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø¹ÙˆØ¯Ø© Ù„Ù„Ø±Ø¦ÙŠØ³ÙŠØ©'**
  String get backToHome;

  /// No description provided for @confirmBooking.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ£ÙƒÙŠØ¯ Ø§Ù„Ø­Ø¬Ø²'**
  String get confirmBooking;

  /// No description provided for @fillAllRequired.
  ///
  /// In ar, this message translates to:
  /// **'ÙŠØ±Ø¬Ù‰ Ù…Ù„Ø¡ Ø¬Ù…ÙŠØ¹ Ø§Ù„Ø­Ù‚ÙˆÙ„ Ø§Ù„Ù…Ø·Ù„ÙˆØ¨Ø©'**
  String get fillAllRequired;

  /// No description provided for @fillAllDropdowns.
  ///
  /// In ar, this message translates to:
  /// **'ÙŠØ±Ø¬Ù‰ Ù…Ù„Ø¡ Ø¬Ù…ÙŠØ¹ Ø§Ù„Ù‚ÙˆØ§Ø¦Ù… Ø§Ù„Ù…Ù†Ø³Ø¯Ù„Ø©'**
  String get fillAllDropdowns;

  /// No description provided for @notesOptional.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ù„Ø§Ø­Ø¸Ø§Øª (Ø§Ø®ØªÙŠØ§Ø±ÙŠ)'**
  String get notesOptional;

  /// No description provided for @anySpecialRequests.
  ///
  /// In ar, this message translates to:
  /// **'Ø£ÙŠ Ø·Ù„Ø¨Ø§Øª Ø®Ø§ØµØ©...'**
  String get anySpecialRequests;

  /// No description provided for @vehicleSaved.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø­ÙØ¸ Ø§Ù„Ù…Ø±ÙƒØ¨Ø©'**
  String get vehicleSaved;

  /// No description provided for @saveVehicle.
  ///
  /// In ar, this message translates to:
  /// **'Ø­ÙØ¸ Ø§Ù„Ù…Ø±ÙƒØ¨Ø©'**
  String get saveVehicle;

  /// No description provided for @failedToLoadVehicles.
  ///
  /// In ar, this message translates to:
  /// **'ÙØ´Ù„ ÙÙŠ ØªØ­Ù…ÙŠÙ„ Ø§Ù„Ù…Ø±ÙƒØ¨Ø§Øª'**
  String get failedToLoadVehicles;

  /// No description provided for @jobDetails.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙØ§ØµÙŠÙ„ Ø§Ù„Ø¹Ù…Ù„'**
  String get jobDetails;

  /// No description provided for @notStarted.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ù… ÙŠØ¨Ø¯Ø£'**
  String get notStarted;

  /// No description provided for @startJob.
  ///
  /// In ar, this message translates to:
  /// **'Ø¨Ø¯Ø¡ Ø§Ù„Ø¹Ù…Ù„'**
  String get startJob;

  /// No description provided for @markComplete.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ­Ø¯ÙŠØ¯ ÙƒÙ…ÙƒØªÙ…Ù„'**
  String get markComplete;

  /// No description provided for @writeAReview.
  ///
  /// In ar, this message translates to:
  /// **'Ø§ÙƒØªØ¨ ØªÙ‚ÙŠÙŠÙ…'**
  String get writeAReview;

  /// No description provided for @howWasYourExperience.
  ///
  /// In ar, this message translates to:
  /// **'ÙƒÙŠÙ ÙƒØ§Ù†Øª ØªØ¬Ø±Ø¨ØªÙƒØŸ'**
  String get howWasYourExperience;

  /// No description provided for @tapToRate.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø¶ØºØ· Ù„Ù„ØªÙ‚ÙŠÙŠÙ…'**
  String get tapToRate;

  /// No description provided for @commentOptional.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ¹Ù„ÙŠÙ‚ (Ø§Ø®ØªÙŠØ§Ø±ÙŠ)'**
  String get commentOptional;

  /// No description provided for @tellUsAboutExperience.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø®Ø¨Ø±Ù†Ø§ Ø¹Ù† ØªØ¬Ø±Ø¨ØªÙƒ...'**
  String get tellUsAboutExperience;

  /// No description provided for @submitReview.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„ØªÙ‚ÙŠÙŠÙ…'**
  String get submitReview;

  /// No description provided for @reviewSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„ØªÙ‚ÙŠÙŠÙ…!'**
  String get reviewSubmitted;

  /// No description provided for @missingBookingId.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø¹Ø±Ù‘Ù Ø§Ù„Ø­Ø¬Ø² Ù…ÙÙ‚ÙˆØ¯'**
  String get missingBookingId;

  /// No description provided for @readAll.
  ///
  /// In ar, this message translates to:
  /// **'Ù‚Ø±Ø§Ø¡Ø© Ø§Ù„ÙƒÙ„'**
  String get readAll;

  /// No description provided for @thinking.
  ///
  /// In ar, this message translates to:
  /// **'Ø¬Ø§Ø±ÙŠ Ø§Ù„ØªÙÙƒÙŠØ±...'**
  String get thinking;

  /// No description provided for @noConversationsYet.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ù…Ø­Ø§Ø¯Ø«Ø§Øª Ø¨Ø¹Ø¯\nØ§Ø³Ø£Ù„ Ø¹Ù† Ù…Ø±ÙƒØ¨ØªÙƒ!'**
  String get noConversationsYet;

  /// No description provided for @aiChat.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø­Ø§Ø¯Ø«Ø© Ø§Ù„Ø°ÙƒØ§Ø¡ Ø§Ù„Ø§ØµØ·Ù†Ø§Ø¹ÙŠ'**
  String get aiChat;

  /// No description provided for @generalQuestion.
  ///
  /// In ar, this message translates to:
  /// **'Ø³Ø¤Ø§Ù„ Ø¹Ø§Ù…'**
  String get generalQuestion;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'Ø­ÙØ¸ Ø§Ù„ØªØºÙŠÙŠØ±Ø§Øª'**
  String get saveChanges;

  /// No description provided for @emailCantBeChanged.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ÙŠÙ…ÙƒÙ† ØªØºÙŠÙŠØ± Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ.'**
  String get emailCantBeChanged;

  /// No description provided for @profileUpdated.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… ØªØ­Ø¯ÙŠØ« Ø§Ù„Ù…Ù„Ù Ø§Ù„Ø´Ø®ØµÙŠ'**
  String get profileUpdated;

  /// No description provided for @passwordUpdated.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… ØªØ­Ø¯ÙŠØ« ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±'**
  String get passwordUpdated;

  /// No description provided for @confirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ£ÙƒÙŠØ¯ ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±'**
  String get confirmPassword;

  /// No description provided for @minSixChars.
  ///
  /// In ar, this message translates to:
  /// **'Ù¦ Ø£Ø­Ø±Ù Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„'**
  String get minSixChars;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In ar, this message translates to:
  /// **'ÙƒÙ„Ù…Ø§Øª Ø§Ù„Ù…Ø±ÙˆØ± ØºÙŠØ± Ù…ØªØ·Ø§Ø¨Ù‚Ø©'**
  String get passwordsDoNotMatch;

  /// No description provided for @updatePassword.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ­Ø¯ÙŠØ« ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±'**
  String get updatePassword;

  /// No description provided for @required.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø·Ù„ÙˆØ¨'**
  String get required;

  /// No description provided for @welcomeOwner.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø±Ø­Ø¨Ø§Ù‹ØŒ'**
  String get welcomeOwner;

  /// No description provided for @noWorkshopYet.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ ÙˆØ±Ø´Ø© Ø¨Ø¹Ø¯'**
  String get noWorkshopYet;

  /// No description provided for @avgRating.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ØªÙˆØ³Ø· Ø§Ù„ØªÙ‚ÙŠÙŠÙ…'**
  String get avgRating;

  /// No description provided for @yourReply.
  ///
  /// In ar, this message translates to:
  /// **'Ø±Ø¯Ùƒ'**
  String get yourReply;

  /// No description provided for @reply.
  ///
  /// In ar, this message translates to:
  /// **'Ø±Ø¯'**
  String get reply;

  /// No description provided for @writeYourReply.
  ///
  /// In ar, this message translates to:
  /// **'Ø§ÙƒØªØ¨ Ø±Ø¯Ùƒ...'**
  String get writeYourReply;

  /// No description provided for @send.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø±Ø³Ø§Ù„'**
  String get send;

  /// No description provided for @workshopSaved.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø­ÙØ¸ Ø§Ù„ÙˆØ±Ø´Ø©'**
  String get workshopSaved;

  /// No description provided for @workingHoursSaved.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø­ÙØ¸ Ø³Ø§Ø¹Ø§Øª Ø§Ù„Ø¹Ù…Ù„'**
  String get workingHoursSaved;

  /// No description provided for @noteSaved.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø¥Ø¶Ø§ÙØ© Ø§Ù„Ù…Ù„Ø§Ø­Ø¸Ø© Ø¨Ù†Ø¬Ø§Ø­'**
  String get noteSaved;

  /// No description provided for @replySent.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø±Ø¯ Ø¨Ù†Ø¬Ø§Ø­'**
  String get replySent;

  /// No description provided for @bookingCreated.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø¥Ù†Ø´Ø§Ø¡ Ø§Ù„Ø­Ø¬Ø² Ø¨Ù†Ø¬Ø§Ø­'**
  String get bookingCreated;

  /// No description provided for @saveHours.
  ///
  /// In ar, this message translates to:
  /// **'Ø­ÙØ¸ Ø§Ù„Ø³Ø§Ø¹Ø§Øª'**
  String get saveHours;

  /// No description provided for @adminPanel.
  ///
  /// In ar, this message translates to:
  /// **'Ù„ÙˆØ­Ø© Ø§Ù„Ø¥Ø¯Ø§Ø±Ø©'**
  String get adminPanel;

  /// No description provided for @needsAttention.
  ///
  /// In ar, this message translates to:
  /// **'ÙŠØ­ØªØ§Ø¬ Ø§Ù†ØªØ¨Ø§Ù‡'**
  String get needsAttention;

  /// No description provided for @management.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø¥Ø¯Ø§Ø±Ø©'**
  String get management;

  /// No description provided for @manageUsers.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¯Ø§Ø±Ø© Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù…ÙŠÙ†'**
  String get manageUsers;

  /// No description provided for @manageWorkshops.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¯Ø§Ø±Ø© Ø§Ù„ÙˆØ±Ø´'**
  String get manageWorkshops;

  /// No description provided for @lookupsHub.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø±ÙƒØ² Ø§Ù„Ø¨ÙŠØ§Ù†Ø§Øª'**
  String get lookupsHub;

  /// No description provided for @broadcastNotification.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø´Ø¹Ø§Ø± Ø¹Ø§Ù…'**
  String get broadcastNotification;

  /// No description provided for @pendingWorkshopApprovals.
  ///
  /// In ar, this message translates to:
  /// **'ÙˆØ±Ø´ Ø¨Ø§Ù†ØªØ¸Ø§Ø± Ø§Ù„Ù…ÙˆØ§ÙÙ‚Ø©'**
  String get pendingWorkshopApprovals;

  /// No description provided for @pendingWorkshopUpdates.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ­Ø¯ÙŠØ«Ø§Øª ÙˆØ±Ø´ Ø¨Ø§Ù†ØªØ¸Ø§Ø± Ø§Ù„Ù…Ø±Ø§Ø¬Ø¹Ø©'**
  String get pendingWorkshopUpdates;

  /// No description provided for @reviewsToModerate.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ‚ÙŠÙŠÙ…Ø§Øª Ø¨Ø­Ø§Ø¬Ø© Ù„Ù„Ù…Ø±Ø§Ø¬Ø¹Ø©'**
  String get reviewsToModerate;

  /// No description provided for @users.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù…ÙˆÙ†'**
  String get users;

  /// No description provided for @workshops.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ÙˆØ±Ø´'**
  String get workshops;

  /// No description provided for @lookups.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø¨ÙŠØ§Ù†Ø§Øª Ø§Ù„Ù…Ø±Ø¬Ø¹ÙŠØ©'**
  String get lookups;

  /// No description provided for @active.
  ///
  /// In ar, this message translates to:
  /// **'Ù†Ø´Ø·'**
  String get active;

  /// No description provided for @disabled.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø¹Ø·Ù‘Ù„'**
  String get disabled;

  /// No description provided for @suspend.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ¹Ù„ÙŠÙ‚'**
  String get suspend;

  /// No description provided for @restore.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø³ØªØ¹Ø§Ø¯Ø©'**
  String get restore;

  /// No description provided for @pendingApprovals.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù…ÙˆØ§ÙÙ‚Ø§Øª Ø§Ù„Ù…Ø¹Ù„Ù‚Ø©'**
  String get pendingApprovals;

  /// No description provided for @pendingUpdates.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ØªØ­Ø¯ÙŠØ«Ø§Øª Ø§Ù„Ù…Ø¹Ù„Ù‚Ø©'**
  String get pendingUpdates;

  /// No description provided for @noPendingApprovals.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ù…ÙˆØ§ÙÙ‚Ø§Øª Ù…Ø¹Ù„Ù‚Ø©'**
  String get noPendingApprovals;

  /// No description provided for @noPendingUpdates.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ ØªØ­Ø¯ÙŠØ«Ø§Øª Ù…Ø¹Ù„Ù‚Ø©'**
  String get noPendingUpdates;

  /// No description provided for @rejectWorkshop.
  ///
  /// In ar, this message translates to:
  /// **'Ø±ÙØ¶ Ø§Ù„ÙˆØ±Ø´Ø©'**
  String get rejectWorkshop;

  /// No description provided for @reasonForRejection.
  ///
  /// In ar, this message translates to:
  /// **'Ø³Ø¨Ø¨ Ø§Ù„Ø±ÙØ¶...'**
  String get reasonForRejection;

  /// No description provided for @approve.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ÙˆØ§ÙÙ‚Ø©'**
  String get approve;

  /// No description provided for @reviewModeration.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ø±Ø§Ø¬Ø¹Ø© Ø§Ù„ØªÙ‚ÙŠÙŠÙ…Ø§Øª'**
  String get reviewModeration;

  /// No description provided for @noReviewsToModerate.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ ØªÙ‚ÙŠÙŠÙ…Ø§Øª Ù„Ù„Ù…Ø±Ø§Ø¬Ø¹Ø©'**
  String get noReviewsToModerate;

  /// No description provided for @broadcast.
  ///
  /// In ar, this message translates to:
  /// **'Ø¨Ø«'**
  String get broadcast;

  /// No description provided for @notificationType.
  ///
  /// In ar, this message translates to:
  /// **'Ù†ÙˆØ¹ Ø§Ù„Ø¥Ø´Ø¹Ø§Ø±'**
  String get notificationType;

  /// No description provided for @system.
  ///
  /// In ar, this message translates to:
  /// **'Ù†Ø¸Ø§Ù…'**
  String get system;

  /// No description provided for @promotion.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ±ÙˆÙŠØ¬'**
  String get promotion;

  /// No description provided for @reminder.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ°ÙƒÙŠØ±'**
  String get reminder;

  /// No description provided for @title.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø¹Ù†ÙˆØ§Ù†'**
  String get title;

  /// No description provided for @message.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø±Ø³Ø§Ù„Ø©'**
  String get message;

  /// No description provided for @sendNotification.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø¥Ø´Ø¹Ø§Ø±'**
  String get sendNotification;

  /// No description provided for @notificationSent.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø¥Ø´Ø¹Ø§Ø±!'**
  String get notificationSent;

  /// No description provided for @fillAllFields.
  ///
  /// In ar, this message translates to:
  /// **'ÙŠØ±Ø¬Ù‰ Ù…Ù„Ø¡ Ø¬Ù…ÙŠØ¹ Ø§Ù„Ø­Ù‚ÙˆÙ„'**
  String get fillAllFields;

  /// No description provided for @brandsAndModels.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ù…Ø§Ø±ÙƒØ§Øª ÙˆØ§Ù„Ù…ÙˆØ¯ÙŠÙ„Ø§Øª'**
  String get brandsAndModels;

  /// No description provided for @colors.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø£Ù„ÙˆØ§Ù†'**
  String get colors;

  /// No description provided for @addBrand.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¶Ø§ÙØ© Ù…Ø§Ø±ÙƒØ©'**
  String get addBrand;

  /// No description provided for @brandName.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø³Ù… Ø§Ù„Ù…Ø§Ø±ÙƒØ©'**
  String get brandName;

  /// No description provided for @addColor.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¶Ø§ÙØ© Ù„ÙˆÙ†'**
  String get addColor;

  /// No description provided for @colorName.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø³Ù… Ø§Ù„Ù„ÙˆÙ†'**
  String get colorName;

  /// No description provided for @noBrandsYet.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ù…Ø§Ø±ÙƒØ§Øª Ø¨Ø¹Ø¯'**
  String get noBrandsYet;

  /// No description provided for @noColorsYet.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø£Ù„ÙˆØ§Ù† Ø¨Ø¹Ø¯'**
  String get noColorsYet;

  /// No description provided for @noServicesYet.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø®Ø¯Ù…Ø§Øª Ø¨Ø¹Ø¯'**
  String get noServicesYet;

  /// No description provided for @termsAndConditions.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø´Ø±ÙˆØ· ÙˆØ§Ù„Ø£Ø­ÙƒØ§Ù…'**
  String get termsAndConditions;

  /// No description provided for @privacyPolicy.
  ///
  /// In ar, this message translates to:
  /// **'Ø³ÙŠØ§Ø³Ø© Ø§Ù„Ø®ØµÙˆØµÙŠØ©'**
  String get privacyPolicy;

  /// No description provided for @iAccept.
  ///
  /// In ar, this message translates to:
  /// **'Ø£ÙˆØ§ÙÙ‚'**
  String get iAccept;

  /// No description provided for @lastUpdated.
  ///
  /// In ar, this message translates to:
  /// **'Ø¢Ø®Ø± ØªØ­Ø¯ÙŠØ«'**
  String get lastUpdated;

  /// No description provided for @selectLanguage.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø®ØªØ± Ø§Ù„Ù„ØºØ©'**
  String get selectLanguage;

  /// No description provided for @chooseYourLanguage.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø®ØªØ± Ø§Ù„Ù„ØºØ© Ø§Ù„ØªÙŠ ØªØ±ÙŠØ¯ Ø§Ø³ØªØ®Ø¯Ø§Ù…Ù‡Ø§ ÙÙŠ ÙˆØ±Ø´Ø©'**
  String get chooseYourLanguage;

  /// No description provided for @verifyYourEmail.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ£ÙƒÙŠØ¯ Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ'**
  String get verifyYourEmail;

  /// No description provided for @weSentCodeTo.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø±Ø³Ù„Ù†Ø§ Ø±Ù…Ø² ØªØ­Ù‚Ù‚ Ù…ÙƒÙˆÙ† Ù…Ù† 6 Ø£Ø±Ù‚Ø§Ù… Ø¥Ù„Ù‰'**
  String get weSentCodeTo;

  /// No description provided for @verify.
  ///
  /// In ar, this message translates to:
  /// **'ØªØ£ÙƒÙŠØ¯'**
  String get verify;

  /// No description provided for @didntGetCode.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ù… ÙŠØµÙ„Ùƒ Ø§Ù„Ø±Ù…Ø²ØŸ'**
  String get didntGetCode;

  /// No description provided for @resend.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¹Ø§Ø¯Ø© Ø§Ù„Ø¥Ø±Ø³Ø§Ù„'**
  String get resend;

  /// No description provided for @resendIn.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¹Ø§Ø¯Ø© Ø§Ù„Ø¥Ø±Ø³Ø§Ù„ Ø®Ù„Ø§Ù„ 00:{seconds}'**
  String resendIn(int seconds);

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'Ù†Ø³ÙŠØª ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±ØŸ'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¹Ø§Ø¯Ø© ØªØ¹ÙŠÙŠÙ† ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø¯Ø®Ù„ Ø¨Ø±ÙŠØ¯Ùƒ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ ÙˆØ³Ù†Ø±Ø³Ù„ Ù„Ùƒ Ø±Ù…Ø² ØªØ­Ù‚Ù‚.'**
  String get forgotPasswordDescription;

  /// No description provided for @sendResetCode.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø±Ø³Ø§Ù„ Ø±Ù…Ø² Ø§Ù„ØªØ­Ù‚Ù‚'**
  String get sendResetCode;

  /// No description provided for @resetPassword.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¹Ø§Ø¯Ø© ØªØ¹ÙŠÙŠÙ† ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±'**
  String get resetPassword;

  /// No description provided for @verificationCode.
  ///
  /// In ar, this message translates to:
  /// **'Ø±Ù…Ø² Ø§Ù„ØªØ­Ù‚Ù‚'**
  String get verificationCode;

  /// No description provided for @otpMustBeSixDigits.
  ///
  /// In ar, this message translates to:
  /// **'Ø£Ø¯Ø®Ù„ Ø§Ù„Ø±Ù…Ø² Ø§Ù„Ù…ÙƒÙˆÙ† Ù…Ù† 6 Ø£Ø±Ù‚Ø§Ù…'**
  String get otpMustBeSixDigits;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ…Øª Ø¥Ø¹Ø§Ø¯Ø© ØªØ¹ÙŠÙŠÙ† ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ± Ø¨Ù†Ø¬Ø§Ø­'**
  String get passwordResetSuccess;

  /// No description provided for @passwordCannotBeSpaces.
  ///
  /// In ar, this message translates to:
  /// **'Ù„Ø§ ÙŠÙ…ÙƒÙ† Ø£Ù† ØªÙƒÙˆÙ† ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ± Ù…Ø³Ø§ÙØ§Øª ÙÙ‚Ø·'**
  String get passwordCannotBeSpaces;

  /// No description provided for @passwordRequirementLength.
  ///
  /// In ar, this message translates to:
  /// **'8 Ø£Ø­Ø±Ù Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„'**
  String get passwordRequirementLength;

  /// No description provided for @passwordRequirementUppercase.
  ///
  /// In ar, this message translates to:
  /// **'Ø­Ø±Ù ÙƒØ¨ÙŠØ± ÙˆØ§Ø­Ø¯ Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„ (A-Z)'**
  String get passwordRequirementUppercase;

  /// No description provided for @passwordRequirementLowercase.
  ///
  /// In ar, this message translates to:
  /// **'Ø­Ø±Ù ØµØºÙŠØ± ÙˆØ§Ø­Ø¯ Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„ (a-z)'**
  String get passwordRequirementLowercase;

  /// No description provided for @passwordRequirementNumber.
  ///
  /// In ar, this message translates to:
  /// **'Ø±Ù‚Ù… ÙˆØ§Ø­Ø¯ Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„ (0-9)'**
  String get passwordRequirementNumber;

  /// No description provided for @passwordRequirementSpecial.
  ///
  /// In ar, this message translates to:
  /// **'Ø±Ù…Ø² Ø®Ø§Øµ ÙˆØ§Ø­Ø¯ Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„ (@\$!%*?&#)'**
  String get passwordRequirementSpecial;

  /// No description provided for @passwordStrengthVeryWeak.
  ///
  /// In ar, this message translates to:
  /// **'Ø¶Ø¹ÙŠÙØ© Ø¬Ø¯Ø§'**
  String get passwordStrengthVeryWeak;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In ar, this message translates to:
  /// **'Ø¶Ø¹ÙŠÙØ©'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In ar, this message translates to:
  /// **'Ù…ØªÙˆØ³Ø·Ø©'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthGood.
  ///
  /// In ar, this message translates to:
  /// **'Ø¬ÙŠØ¯Ø©'**
  String get passwordStrengthGood;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In ar, this message translates to:
  /// **'Ù‚ÙˆÙŠØ©'**
  String get passwordStrengthStrong;

  /// No description provided for @loadingYourGarage.
  ///
  /// In ar, this message translates to:
  /// **'Ø¬Ø§Ø±ÙŠ ØªØ­Ù…ÙŠÙ„ Ø§Ù„Ù…Ø±Ø¢Ø¨...'**
  String get loadingYourGarage;

  /// No description provided for @otpResentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙ… Ø¥Ø±Ø³Ø§Ù„ Ø±Ù…Ø² ØªØ­Ù‚Ù‚ Ø¬Ø¯ÙŠØ¯'**
  String get otpResentSuccess;

  /// No description provided for @workshopPendingApprovalMessage.
  ///
  /// In ar, this message translates to:
  /// **'ÙˆØ±Ø´ØªÙƒ Ù‚ÙŠØ¯ Ù…Ø±Ø§Ø¬Ø¹Ø© Ø§Ù„Ø¥Ø¯Ø§Ø±Ø©.'**
  String get workshopPendingApprovalMessage;

  /// No description provided for @jobInfo.
  ///
  /// In ar, this message translates to:
  /// **'ØªÙØ§ØµÙŠÙ„ Ø§Ù„Ù…Ù‡Ù…Ø©'**
  String get jobInfo;

  /// No description provided for @workshop.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ÙˆØ±Ø´Ø©'**
  String get workshop;

  /// No description provided for @service.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø®Ø¯Ù…Ø©'**
  String get service;

  /// No description provided for @vehicle.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø³ÙŠØ§Ø±Ø©'**
  String get vehicle;

  /// No description provided for @date.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ØªØ§Ø±ÙŠØ®'**
  String get date;

  /// No description provided for @time.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„ÙˆÙ‚Øª'**
  String get time;

  /// No description provided for @jobNotes.
  ///
  /// In ar, this message translates to:
  /// **'Ù…Ù„Ø§Ø­Ø¸Ø§Øª Ø§Ù„Ù…Ù‡Ù…Ø©'**
  String get jobNotes;

  /// No description provided for @theme.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ù„Ø³Ù…Ø©'**
  String get theme;

  /// No description provided for @selectTheme.
  ///
  /// In ar, this message translates to:
  /// **'Ø§Ø®ØªØ± Ø§Ù„Ø³Ù…Ø©'**
  String get selectTheme;

  /// No description provided for @lightTheme.
  ///
  /// In ar, this message translates to:
  /// **'ÙØ§ØªØ­'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In ar, this message translates to:
  /// **'Ø¯Ø§ÙƒÙ†'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In ar, this message translates to:
  /// **'Ø¥Ø¹Ø¯Ø§Ø¯ Ø§Ù„Ø¬Ù‡Ø§Ø²'**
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
