// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SEn extends S {
  SEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Warsha';

  @override
  String get login => 'Login';

  @override
  String get rememberMe => 'Remember Me';

  @override
  String get register => 'Register';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get fullNameArabic => 'Full Name (Arabic)';

  @override
  String get fullNameArabicHint =>
      'Optional — shown instead of your name above when the app is in Arabic';

  @override
  String get customer => 'Customer';

  @override
  String get workshopOwner => 'Workshop Owner';

  @override
  String get admin => 'Admin';

  @override
  String get welcome => 'Welcome to Warsha';

  @override
  String get onboardingTitle1 => 'Find a Workshop';

  @override
  String get onboardingDesc1 => 'Find the best workshops near you';

  @override
  String get onboardingTitle2 => 'Book Your Appointment';

  @override
  String get onboardingDesc2 =>
      'Easily book a maintenance appointment for your car';

  @override
  String get onboardingTitle3 => 'Track Your Car';

  @override
  String get onboardingDesc3 =>
      'Track your car maintenance status in real time';

  @override
  String get getStarted => 'Get Started';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get guestUserFallback => 'User';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get registerAs => 'Register as';

  @override
  String get myVehicles => 'My Vehicles';

  @override
  String get addVehicle => 'Add Vehicle';

  @override
  String get editVehicle => 'Edit Vehicle';

  @override
  String get brand => 'Brand';

  @override
  String get model => 'Model';

  @override
  String get year => 'Year';

  @override
  String get plateNumber => 'Plate Number';

  @override
  String get mileage => 'Mileage';

  @override
  String get color => 'Color';

  @override
  String get transmissionType => 'Transmission';

  @override
  String get search => 'Search';

  @override
  String get searchWorkshops => 'Search Workshops';

  @override
  String get nearby => 'Nearby';

  @override
  String get nearbyWorkshops => 'Nearby Workshops';

  @override
  String get bookNow => 'Book Now';

  @override
  String get myBookings => 'My Bookings';

  @override
  String get bookingRequests => 'Booking Requests';

  @override
  String get createBooking => 'Create Booking';

  @override
  String get selectVehicle => 'Select Vehicle';

  @override
  String get selectService => 'Select Service';

  @override
  String get selectDate => 'Select Date';

  @override
  String get selectTime => 'Select Time';

  @override
  String get notes => 'Notes';

  @override
  String get pending => 'Pending';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get completed => 'Completed';

  @override
  String get rejected => 'Rejected';

  @override
  String get waiting => 'Waiting';

  @override
  String get inProgress => 'In Progress';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark All Read';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get changePassword => 'Change Password';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get logout => 'Logout';

  @override
  String get logoutAll => 'Logout from All Devices';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get aiAssistant => 'AI Assistant';

  @override
  String get askAboutYourCar => 'Ask about your car';

  @override
  String get typeYourQuestion => 'Type your question...';

  @override
  String get reviews => 'Reviews';

  @override
  String get myReviews => 'My Reviews';

  @override
  String get writeReview => 'Write Review';

  @override
  String get replyToReview => 'Reply to Review';

  @override
  String get rating => 'Rating';

  @override
  String get comment => 'Comment';

  @override
  String get jobs => 'Jobs';

  @override
  String get myJobs => 'My Jobs';

  @override
  String get workshopJobs => 'Workshop Jobs';

  @override
  String get updateStatus => 'Update Status';

  @override
  String get addNote => 'Add Note';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get totalVehicles => 'Total Vehicles';

  @override
  String get upcomingBookings => 'Upcoming Bookings';

  @override
  String get unreadNotifications => 'Unread Notifications';

  @override
  String get serviceReminders => 'Service Reminders';

  @override
  String get todaysBookings => 'Today\'s Bookings';

  @override
  String get activeJobs => 'Active Jobs';

  @override
  String get totalCustomers => 'Total Customers';

  @override
  String get averageRating => 'Average Rating';

  @override
  String get recentReviews => 'Recent Reviews';

  @override
  String get myWorkshop => 'My Workshop';

  @override
  String get createWorkshop => 'Create Workshop';

  @override
  String get editWorkshop => 'Edit Workshop';

  @override
  String get workshopName => 'Workshop Name';

  @override
  String get workshopDescription => 'Description';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get services => 'Services';

  @override
  String get selectAtLeastOneService => 'Please select at least one service';

  @override
  String get selectAtLeastOneBrand =>
      'Please select at least one brand, or mark this workshop as serving all brands';

  @override
  String get searchServices => 'Search services';

  @override
  String servicesSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get clearSelection => 'Clear';

  @override
  String get noServicesFound => 'No services found';

  @override
  String get tryDifferentSearchTerm => 'Try a different search term';

  @override
  String get otherServiceCategory => 'Other';

  @override
  String get photos => 'Photos';

  @override
  String get pendingApproval => 'Pending Approval';

  @override
  String get approved => 'Approved';

  @override
  String get suspended => 'Suspended';

  @override
  String get noData => 'No Data';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get reject => 'Reject';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get submit => 'Submit';

  @override
  String get error => 'Error';

  @override
  String get networkError => 'Check your internet connection';

  @override
  String get sessionExpired => 'Session expired, please login again';

  @override
  String get unknownError => 'An unexpected error occurred';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get home => 'Home';

  @override
  String get all => 'All';

  @override
  String get viewAll => 'View All';

  @override
  String get bookingCancelled => 'Booking cancelled';

  @override
  String get bookingConfirmed => 'Booking confirmed';

  @override
  String get bookingRejected => 'Booking rejected';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get deleteVehicleConfirm => 'Do you want to delete this vehicle?';

  @override
  String get cancelBookingConfirm => 'Do you want to cancel this booking?';

  @override
  String get deleteAccountConfirm =>
      'Do you want to delete your account? This action cannot be undone.';

  @override
  String get deleteAccountReviewNotice =>
      'Your request will be reviewed by an admin, and your account will then be completely deleted. This action cannot be undone.';

  @override
  String get logoutConfirm => 'Do you want to logout?';

  @override
  String get km => 'km';

  @override
  String get conversations => 'Conversations';

  @override
  String get noConversations => 'No conversations';

  @override
  String get noVehicles => 'No vehicles';

  @override
  String get noBookings => 'No bookings';

  @override
  String get noJobs => 'No jobs';

  @override
  String get noReviews => 'No reviews';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get workshopNotApproved => 'Workshop is pending approval';

  @override
  String get cannotDeleteVehicleWithBookings =>
      'Cannot delete a vehicle with active bookings';

  @override
  String get open => 'Open';

  @override
  String get closed => 'Closed';

  @override
  String get toggleOpen => 'Toggle Workshop Status';

  @override
  String get workingHours => 'Working Hours';

  @override
  String get setWorkingHours => 'Set Working Hours';

  @override
  String get openTime => 'Open Time';

  @override
  String get closeTime => 'Close Time';

  @override
  String get locationUnavailable =>
      'Your location could not be detected. The workshop will be created without precise coordinates — you can update this later.';

  @override
  String get updateLocation => 'Update location';

  @override
  String get detectMyLocation => 'Detect my current location';

  @override
  String get locationDetected => 'Location detected';

  @override
  String get locationUpdateFailed =>
      'Your location could not be detected. Please try again.';

  @override
  String get missingLocationBanner =>
      'Add your workshop\'s location and Google Maps link so customers can find you in \"Nearby\" search.';

  @override
  String get dayClosed => 'Closed this day';

  @override
  String get sunday => 'Sunday';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get workshopCurrentlyOpen => 'Workshop is currently open';

  @override
  String get workshopCurrentlyClosed => 'Workshop is currently closed';

  @override
  String get goodMorning => 'Good Morning,';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get findAWorkshop => 'Find a Workshop';

  @override
  String get searchOrBrowseNearby => 'Search or browse nearby';

  @override
  String get registerNewVehicle => 'Register a new vehicle';

  @override
  String get askAboutYourVehicle => 'Ask about your vehicle';

  @override
  String get searchWorkshopsByName => 'Search for workshops by name';

  @override
  String get tapNearbyToFind => 'Tap Nearby to find workshops near you';

  @override
  String workshopsFound(int count) {
    return '$count workshops found';
  }

  @override
  String get searchByName => 'Search by Name';

  @override
  String get about => 'About';

  @override
  String get bookAService => 'Book a Service';

  @override
  String get viewOnGoogleMaps => 'View on Google Maps';

  @override
  String get locationPermissionRequired =>
      'Location permission is required for nearby search';

  @override
  String get enableLocationServices => 'Please enable location services';

  @override
  String get noNearbyWorkshopsShowingAll =>
      'No workshops found nearby — showing all workshops';

  @override
  String get locationServicesOffBanner => 'Location services appear to be off.';

  @override
  String get locationPermissionNeededBanner =>
      'Location permission is needed to show nearby workshops.';

  @override
  String get openLocationSettingsAction => 'Open Settings';

  @override
  String get deleteConversationTitle => 'Delete this conversation?';

  @override
  String get deleteConversationWarning =>
      'This chat and its messages will be permanently deleted.';

  @override
  String get deleteConversationFailed =>
      'Couldn\'t delete this conversation. Please try again.';

  @override
  String get bookingDetails => 'Booking Details';

  @override
  String get bookingConfirmedTitle => 'Booking Confirmed';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String get fillAllRequired => 'Please fill all required fields';

  @override
  String get fillAllDropdowns => 'Please fill all dropdowns';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get anySpecialRequests => 'Any special requests...';

  @override
  String get vehicleSaved => 'Vehicle saved';

  @override
  String get saveVehicle => 'Save Vehicle';

  @override
  String get failedToLoadVehicles => 'Failed to load vehicles';

  @override
  String get jobDetails => 'Job Details';

  @override
  String get notStarted => 'Not started';

  @override
  String get startJob => 'Start Job';

  @override
  String get markComplete => 'Mark Complete';

  @override
  String get writeAReview => 'Write a Review';

  @override
  String get howWasYourExperience => 'How was your experience?';

  @override
  String get tapToRate => 'Tap to rate';

  @override
  String get commentOptional => 'Comment (optional)';

  @override
  String get tellUsAboutExperience => 'Tell us about your experience...';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get reviewSubmitted => 'Review submitted!';

  @override
  String get missingBookingId => 'Missing booking ID';

  @override
  String get readAll => 'Read All';

  @override
  String get thinking => 'Thinking...';

  @override
  String get noConversationsYet =>
      'No conversations yet\nAsk about your vehicle!';

  @override
  String get aiChat => 'AI Chat';

  @override
  String get generalQuestion => 'General Question';

  @override
  String get startFirstChat => 'Start a chat';

  @override
  String get addVehicleFirstForAi =>
      'Add a vehicle first to get advice tailored to your car.';

  @override
  String get whichCarToAskAbout => 'Which car do you want to talk about?';

  @override
  String get askGeneralQuestion => 'Ask a general question (no specific car)';

  @override
  String askFirstQuestionAbout(String vehicle) {
    return 'Ask me anything about your $vehicle';
  }

  @override
  String get askFirstQuestionGeneral => 'Ask me anything about car care';

  @override
  String get suggestedQuestionNextService => 'When\'s my next service due?';

  @override
  String get suggestedQuestionCheckEngine => 'Why is my check-engine light on?';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get emailCantBeChanged => 'Email can\'t be changed.';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get passwordUpdated => 'Password updated';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get minSixChars => 'Min 6 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get required => 'Required';

  @override
  String get welcomeOwner => 'Welcome,';

  @override
  String get noWorkshopYet => 'No workshop yet';

  @override
  String get noWorkshopYetSubtitle =>
      'Set up your workshop profile so customers can find you, book services, and start sending you jobs.';

  @override
  String get avgRating => 'Avg Rating';

  @override
  String get yourReply => 'Your Reply';

  @override
  String get reply => 'Reply';

  @override
  String get writeYourReply => 'Write your reply...';

  @override
  String get send => 'Send';

  @override
  String get workshopSaved => 'Workshop saved';

  @override
  String get workingHoursSaved => 'Working hours saved';

  @override
  String get setWorkingHoursPromptTitle => 'Set your working hours';

  @override
  String get setWorkingHoursPromptMessage =>
      'Let customers know when you\'re open so they can book with confidence.';

  @override
  String get setWorkingHoursNow => 'Set Working Hours';

  @override
  String get noteSaved => 'Note added successfully';

  @override
  String get replySent => 'Reply sent successfully';

  @override
  String get bookingCreated => 'Booking created successfully';

  @override
  String get saveHours => 'Save Hours';

  @override
  String get adminPanel => 'Admin Panel';

  @override
  String get needsAttention => 'Needs Attention';

  @override
  String get management => 'Management';

  @override
  String get manageUsers => 'Manage Users';

  @override
  String get manageWorkshops => 'Manage Workshops';

  @override
  String get lookupsHub => 'Lookups Hub';

  @override
  String get broadcastNotification => 'Broadcast Notification';

  @override
  String get pendingWorkshopApprovals => 'Pending workshop approvals';

  @override
  String get pendingWorkshopUpdates => 'Pending workshop updates';

  @override
  String get reviewsToModerate => 'Reviews to moderate';

  @override
  String get users => 'Users';

  @override
  String get workshops => 'Workshops';

  @override
  String get lookups => 'Lookups';

  @override
  String get active => 'Active';

  @override
  String get disabled => 'Disabled';

  @override
  String get suspend => 'Suspend';

  @override
  String get restore => 'Restore';

  @override
  String get pendingApprovals => 'Pending Approvals';

  @override
  String get pendingUpdates => 'Pending Updates';

  @override
  String get noPendingApprovals => 'No pending approvals';

  @override
  String get noPendingUpdates => 'No pending updates';

  @override
  String get rejectWorkshop => 'Reject Workshop';

  @override
  String get reasonForRejection => 'Reason for rejection...';

  @override
  String get approve => 'Approve';

  @override
  String get reviewModeration => 'Review Moderation';

  @override
  String get noReviewsToModerate => 'No reviews to moderate';

  @override
  String get broadcast => 'Broadcast';

  @override
  String get notificationType => 'Notification Type';

  @override
  String get system => 'System';

  @override
  String get promotion => 'Promotion';

  @override
  String get reminder => 'Reminder';

  @override
  String get title => 'Title';

  @override
  String get message => 'Message';

  @override
  String get sendNotification => 'Send Notification';

  @override
  String get notificationSent => 'Notification sent!';

  @override
  String get fillAllFields => 'Please fill all fields';

  @override
  String get brandsAndModels => 'Brands & Models';

  @override
  String get colors => 'Colors';

  @override
  String get addBrand => 'Add Brand';

  @override
  String get brandName => 'Brand name';

  @override
  String get addColor => 'Add Color';

  @override
  String get colorName => 'Color name';

  @override
  String get arabicColorName => 'Color name (Arabic)';

  @override
  String get editColor => 'Edit Color';

  @override
  String get noBrandsYet => 'No brands yet';

  @override
  String get noColorsYet => 'No colors yet';

  @override
  String get noServicesYet => 'No services yet';

  @override
  String get termsAndConditions => 'Terms & Conditions';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get iAccept => 'I Accept';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get selectLanguage => 'Select language';

  @override
  String get chooseYourLanguage =>
      'Choose the language you want to use in Warsha';

  @override
  String get verifyYourEmail => 'Verify Your Email';

  @override
  String get weSentCodeTo => 'We\'ve sent a 6-digit code to';

  @override
  String get verify => 'Verify';

  @override
  String get didntGetCode => 'Didn\'t get the code?';

  @override
  String get resend => 'Resend';

  @override
  String resendIn(int seconds) {
    return 'Resend in 00:$seconds';
  }

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordDescription =>
      'Enter your email and we\'ll send you a verification code.';

  @override
  String get sendResetCode => 'Send Reset Code';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get verificationCode => 'Verification Code';

  @override
  String get otpMustBeSixDigits => 'Enter the 6-digit code';

  @override
  String get passwordResetSuccess => 'Password reset successfully';

  @override
  String get passwordCannotBeSpaces => 'Password cannot be only spaces';

  @override
  String get passwordRequirementLength => 'At least 8 characters';

  @override
  String get passwordRequirementUppercase =>
      'At least one uppercase letter (A-Z)';

  @override
  String get passwordRequirementLowercase =>
      'At least one lowercase letter (a-z)';

  @override
  String get passwordRequirementNumber => 'At least one number (0-9)';

  @override
  String get passwordRequirementSpecial =>
      'At least one special character (@\$!%*?&#)';

  @override
  String get passwordStrengthVeryWeak => 'Very weak';

  @override
  String get passwordStrengthWeak => 'Weak';

  @override
  String get passwordStrengthFair => 'Fair';

  @override
  String get passwordStrengthGood => 'Good';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String get loadingYourGarage => 'Loading your garage...';

  @override
  String get otpResentSuccess => 'A new verification code has been sent';

  @override
  String get workshopPendingApprovalMessage =>
      'Your workshop is pending admin approval.';

  @override
  String get jobInfo => 'Job Info';

  @override
  String get workshop => 'Workshop';

  @override
  String get service => 'Service';

  @override
  String get vehicle => 'Vehicle';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get jobNotes => 'Job Notes';

  @override
  String get theme => 'Theme';

  @override
  String get selectTheme => 'Select theme';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get systemTheme => 'System default';

  @override
  String get plateLetterRequired =>
      'Enter at least 1 Arabic letter for the plate';

  @override
  String get plateNumberRequired => 'Enter the plate number digits (e.g. 2594)';

  @override
  String get plateTooManyLetters =>
      'Too many letters — max 3\n(Cairo: 3 letters, Giza: 2 letters, etc.)';

  @override
  String get plateTooManyDigits =>
      'Too many digits — max 4\n(e.g. 2594 or ٢٥٩٤)';

  @override
  String get plateDigitsOnly => 'Numbers must be digits only (0–9 or ٠–٩)';

  @override
  String get vehiclePhotoLabel => 'Vehicle photo';

  @override
  String get vehiclePhotoHint =>
      'Optional. Add a photo from your device or camera.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoSourcePhotos => 'Choose from Photos';

  @override
  String get photoSourceFiles => 'Choose from Files';

  @override
  String get photoSourceCamera => 'Take a photo';

  @override
  String get vehiclePhotoPickFailed =>
      'Couldn\'t select that photo. Please try another image.';

  @override
  String get selectBrandFirst => 'Select a brand first';

  @override
  String get loading => 'Loading...';

  @override
  String selectItem(Object item) {
    return 'Select $item';
  }

  @override
  String get plateTypeLabel => 'Plate Type';

  @override
  String get plateTypePrivate => 'Private (Malaky)';

  @override
  String get plateTypeTaxi => 'Taxi';

  @override
  String get plateTypeCommercial => 'Commercial Truck';

  @override
  String get plateTypeBus => 'Bus / Government';

  @override
  String get plateTypeTourist => 'Tourist / Limousine';

  @override
  String get plateTypeDiplomatic => 'Diplomatic';

  @override
  String get plateTypeCustoms => 'Customs / Temporary';

  @override
  String get plateTypePolice => 'Police';

  @override
  String get done => 'Done';

  @override
  String get apply => 'Apply';

  @override
  String get fillVehicleRequiredFields =>
      'Please fill brand, model, year and transmission';

  @override
  String get immutableVehicleFieldsTooltip =>
      'Brand, model, year and plate can\'t be changed after a vehicle is added.';

  @override
  String get licensePlateLabel => 'License Plate';

  @override
  String get optionalLabel => 'Optional';

  @override
  String get plateFormatHint =>
      'Formats: 1–3 letters + 1–4 digits  (e.g. سجط ١٢٣٤)';

  @override
  String get plateSkipHint => 'Leave both fields blank to skip adding a plate.';

  @override
  String get validPlateFormat => 'Valid plate format';

  @override
  String get noMatches => 'No matches';

  @override
  String get plateNumbersHintWord => 'Numbers';

  @override
  String get plateLettersHintWord => 'Letters';

  @override
  String get yourVehicleFallback => 'Your vehicle';

  @override
  String get noVehiclesAddedYet =>
      'No vehicles added yet.\nAdd your first vehicle to start tracking maintenance.';

  @override
  String get setAsPrimary => 'Set as Primary';

  @override
  String get primaryBadge => 'Primary';

  @override
  String get vehicleDetailsTitle => 'Vehicle Details';

  @override
  String get deleteVehicleTitle => 'Delete Vehicle';

  @override
  String get deleteVehiclePermanentWarning =>
      'This will permanently delete this vehicle and its history. This action cannot be undone.';

  @override
  String get specifications => 'SPECIFICATIONS';

  @override
  String get addVehicleFirstToSearch =>
      'Add a vehicle first to search for workshops.';

  @override
  String get allowLocationAccessTitle => 'Allow location access?';

  @override
  String get allowLocationAccessBody =>
      'Allow location access to see workshops near you, sorted by distance.';

  @override
  String get enableLocationToSeeNearby =>
      'Enable location to see nearby workshops';

  @override
  String get notNow => 'Not now';

  @override
  String get enableLocationAction => 'Enable Location';

  @override
  String get locationPermissionRequiredForThis =>
      'Location permission is required for this';

  @override
  String get findTrustedWorkshopsNearYou => 'Find trusted workshops near you';

  @override
  String get noWorkshopResultsFound =>
      'No results found.\nTry changing your filters or increasing your search radius.';

  @override
  String get quickBook => 'Quick Book';

  @override
  String get premiumLabel => 'Premium';

  @override
  String branchSuffix(String branch) {
    return '$branch branch';
  }

  @override
  String reviewsCount(int count) {
    return '$count reviews';
  }

  @override
  String get filtersTitle => 'Filters';

  @override
  String get clearAll => 'Clear all';

  @override
  String get filterRatingHigh => 'Rating 4.5+';

  @override
  String get filterOpenNow => 'Open Now';

  @override
  String get filterWithin5km => 'Within 5 km';

  @override
  String get filterFavoritesOnly => 'Favorites Only';

  @override
  String get workshopFallbackTitle => 'Workshop';

  @override
  String get workingHoursLabel => 'WORKING HOURS';

  @override
  String get reviewsLabel => 'REVIEWS';

  @override
  String get promotionsOffersLabel => 'PROMOTIONS & OFFERS';

  @override
  String validUntilDate(String date) {
    return 'Valid until $date';
  }

  @override
  String get callLabel => 'Call';

  @override
  String get directionsLabel => 'Directions';

  @override
  String get unableToPlaceCall => 'Unable to place a call from this device.';

  @override
  String get aboutLabel => 'ABOUT';

  @override
  String get noReviewsYet =>
      'No reviews yet. Be the first to book and review this workshop.';

  @override
  String andMoreReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more reviews',
      one: 'and 1 more review',
    );
    return '$_temp0';
  }

  @override
  String get customerFallback => 'Customer';

  @override
  String ratingReviewsSummary(String rating, int count) {
    return '$rating ($count reviews)';
  }

  @override
  String dayPrefix(int day) {
    return 'Day $day';
  }

  @override
  String get yourFleetLabel => 'Your Fleet';

  @override
  String get upcomingLabel => 'Upcoming';

  @override
  String get dashboardPromotionsLabel => 'Promotions & Offers';

  @override
  String get featuredWorkshopLabel => 'Featured Workshop';

  @override
  String get greetingMorning => 'Good morning,';

  @override
  String get greetingAfternoon => 'Good afternoon,';

  @override
  String get greetingEvening => 'Good evening,';

  @override
  String get detailsLabel => 'Details';

  @override
  String get addFirstVehicleTitle => 'Add Your First Vehicle';

  @override
  String get addFirstVehicleSubtitle =>
      'Keep service history, bookings, and reminders in one place.';

  @override
  String get workshopServiceFallback => 'Workshop service';

  @override
  String get cancelBookingTitle => 'Cancel Booking';

  @override
  String get cancelBookingWarning =>
      'Are you sure you want to cancel this booking? This action cannot be undone.';

  @override
  String get keepLabel => 'Keep';

  @override
  String dateAtTime(String date, String time) {
    return '$date at $time';
  }

  @override
  String get noUpcomingBookingsTitle => 'No Upcoming Bookings';

  @override
  String get findWorkshopToGetStarted => 'Find a workshop to get started.';

  @override
  String get offerLabel => 'OFFER';

  @override
  String get goToWorkshop => 'Go to Workshop';

  @override
  String get warshaNewsLabel => 'Warsha News';

  @override
  String get accountLabel => 'Account';

  @override
  String get billingLabel => 'Billing';

  @override
  String get mySubscription => 'My Subscription';

  @override
  String get preferencesLabel => 'Preferences';

  @override
  String get supportLabel => 'Support';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get myTickets => 'My Tickets';

  @override
  String get legalLabel => 'Legal';

  @override
  String get appVersionLabel => 'Warsha v1.0.0';

  @override
  String get signOutTitle => 'Sign Out';

  @override
  String get signOutConfirm =>
      'Are you sure you want to sign out of your account?';

  @override
  String get profileUpdatedSuccessfully => 'Profile updated successfully';

  @override
  String get profilePhotoLabel => 'Profile Photo';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get emailCannotBeChanged => 'Email address cannot be changed.';

  @override
  String get phoneCannotBeChanged => 'Phone number cannot be changed.';

  @override
  String get keepAccountSecure => 'Keep your account secure';

  @override
  String get newPasswordDividerLabel => 'New password';

  @override
  String get newPasswordMustDiffer =>
      'New password must be different from your current password.';

  @override
  String get cancelBookingSimpleWarning =>
      'Are you sure you want to cancel this booking?';

  @override
  String get ratingPoor => 'Poor';

  @override
  String get ratingFair => 'Fair';

  @override
  String get ratingGood => 'Good';

  @override
  String get ratingVeryGood => 'Very Good';

  @override
  String get ratingExcellent => 'Excellent!';

  @override
  String get jobInfoLabel => 'JOB INFO';

  @override
  String get startedLabel => 'Started';

  @override
  String get notesLabel => 'NOTES';

  @override
  String get addVehicleFirstToBook => 'Add a vehicle first to book a service.';

  @override
  String get currentMileageLabel => 'Current Mileage';

  @override
  String get currentMileageHint => 'e.g. 45000';

  @override
  String get pleaseSelectVehicle => 'Please select a vehicle.';

  @override
  String get pleaseSelectService => 'Please select a service.';

  @override
  String get pleaseEnterCurrentMileage =>
      'Please enter the vehicle\'s current mileage.';

  @override
  String get pleaseChooseWorkshop => 'Please choose a workshop.';

  @override
  String get sectionVehicleService => 'Vehicle & Service';

  @override
  String get sectionWorkshop => 'Workshop';

  @override
  String get sectionSchedule => 'Schedule';

  @override
  String get sectionNotes => 'Notes';

  @override
  String get preparingYourBooking => 'Preparing your booking';

  @override
  String get contactingTheWorkshop => 'Contacting the workshop';

  @override
  String get schedulingYourAppointment => 'Scheduling your appointment';

  @override
  String get confirmingYourBooking => 'Confirming your booking';

  @override
  String get failedToUpdateMileage =>
      'Failed to update vehicle mileage. Please try again.';

  @override
  String get shareVehicleIntro => 'Check out my vehicle on Warsha:';

  @override
  String get sharePromoIntro => 'Check out this offer on Warsha:';

  @override
  String get shareWorkshopIntro => 'Check out this workshop on Warsha:';

  @override
  String get selectServiceCategory => 'Select Service Category';

  @override
  String get pleaseSelectServiceCategory => 'Please select a service category.';

  @override
  String get bookings => 'Bookings';

  @override
  String get vehicles => 'Vehicles';

  @override
  String get settings => 'Settings';

  @override
  String get manageInSystemSettings => 'Manage in system settings';

  @override
  String get signOut => 'Sign Out';

  @override
  String get account => 'Account';

  @override
  String get goPro => 'Go Pro';

  @override
  String get goProSubtitle => 'Unlock unlimited access to everything';

  @override
  String get chooseYourPlan => 'Choose Your Plan';

  @override
  String get unlockEverything => 'Unlock everything Warsha offers';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get bestValue => 'BEST VALUE';

  @override
  String get perMonth => '/month';

  @override
  String get perYear => '/year';

  @override
  String get continueLabel => 'Continue';

  @override
  String get processing => 'Processing…';

  @override
  String get noPlanAvailable => 'No plan available right now.';

  @override
  String alreadyOnPlan(String plan) {
    return 'You\'re already on the $plan plan.';
  }

  @override
  String yearlySavings(String price, String percent) {
    return 'Only EGP $price/mo — save $percent%';
  }

  @override
  String get subscriptionDetails => 'Subscription Details';

  @override
  String get managePlan => 'Manage Plan';

  @override
  String get nextBilling => 'Next Billing';

  @override
  String get remainingAiMessages => 'Remaining AI Messages';

  @override
  String aiDailyLimitReached(int count) {
    return 'Daily AI message limit reached ($count remaining). Upgrade to Premium for unlimited access.';
  }

  @override
  String planSuffix(String tier) {
    return '$tier Plan';
  }

  @override
  String get noTicketsYet => 'You haven\'t submitted any tickets yet.';

  @override
  String get categoryGeneral => 'General';

  @override
  String get categoryBug => 'Report a Problem';

  @override
  String get categoryBilling => 'Billing';

  @override
  String get categoryComplaint => 'Complaint';

  @override
  String get howCanWeHelp => 'How can we help?';

  @override
  String get subject => 'Subject';

  @override
  String get subjectRequired => 'Subject is required';

  @override
  String get messageRequired => 'Message is required';

  @override
  String get ticketSubmitted => 'Your ticket has been submitted.';

  @override
  String recommendedForService(String service) {
    return 'Recommended for \"$service\"';
  }

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsServices => 'Services';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsLegal => 'Legal';

  @override
  String get ticketDetails => 'Ticket details';

  @override
  String get yourRequest => 'Your request';

  @override
  String get supportResponse => 'Support response';

  @override
  String get underReview => 'We are reviewing your request.';

  @override
  String get wasThisSolved => 'Was this solved?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get rateSupportExperience => 'Rate your support experience';

  @override
  String get whatStillNeedsHelp => 'What still needs help?';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get unlimited => 'Unlimited';

  @override
  String aiMessagesLeft(int count) {
    return '$count messages remaining';
  }

  @override
  String get thinkingCheckingBasics => 'Checking the basics…';

  @override
  String get thinkingSimpleSteps => 'Putting that into simple steps…';

  @override
  String get thinkingSafestCheck => 'Looking for the safest next check…';

  @override
  String get sources => 'Sources';

  @override
  String openSource(String title) {
    return 'Open source: $title';
  }

  @override
  String get accountClosureNotice =>
      'This closes your account immediately and signs you out. You will no longer be able to sign in. Your profile and activity history are retained for authorised administration; this is account closure, not personal-data erasure.';

  @override
  String get confirmAccountClosure => 'Close account now';
}
