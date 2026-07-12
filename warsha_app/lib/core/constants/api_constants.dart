class ApiConstants {
  static const String baseUrl =
      'https://disciplined-joy-production-ba6b.up.railway.app/api';
  static String get realtimeBaseUrl => baseUrl.endsWith('/api')
      ? baseUrl.substring(0, baseUrl.length - 4)
      : baseUrl;
  static String get lookupHub => '$realtimeBaseUrl/hubs/lookups';

  // Auth
  static const String register = '/Auth/register';
  static const String verifyOtp = '/Auth/verify-otp';
  static const String resendOtp = '/Auth/resend-otp';
  static const String login = '/Auth/login';
  static const String forgotPassword = '/Auth/forgot-password';
  static const String resetPassword = '/Auth/reset-password';
  static const String refresh = '/Auth/refresh';
  static const String logout = '/Auth/logout';
  static const String logoutAll = '/Auth/logout-all';
  static const String changePassword = '/Auth/change-password';

  // User
  static const String userMe = '/User/me';
  static const String userProfile = '/User/profile';
  static const String userAccount = '/User/account';

  // Vehicle
  static const String vehicles = '/Vehicle';
  static String vehicle(String id) => '/Vehicle/$id';
  static String vehicleMileage(String id) => '/Vehicle/$id/mileage';

  // Workshop
  static const String workshops = '/Workshop';
  static String workshop(String id) => '/Workshop/$id';
  static const String myWorkshop = '/Workshop/my';
  static const String workshopSearch = '/Workshop/search';
  static const String workshopNearby = '/Workshop/nearby';
  static String workshopToggleOpen(String id) => '/Workshop/$id/toggle-open';
  static String workshopResubmit(String id) => '/Workshop/$id/resubmit';
  static String workshopWorkingHours(String id) =>
      '/Workshop/$id/working-hours';
  static String workshopPhotos(String id) => '/Workshop/$id/photos';
  static String workshopPhoto(String id, String photoId) =>
      '/Workshop/$id/photos/$photoId';
  static String workshopBranches(String id) => '/Workshop/$id/branches';
  static String workshopBranch(String id, String branchId) =>
      '/Workshop/$id/branches/$branchId';

  // Booking
  static const String bookings = '/Booking';
  static String booking(String id) => '/Booking/$id';
  static const String myBookings = '/Booking/my';
  static String cancelBooking(String id) => '/Booking/$id/cancel';
  static const String workshopRequests = '/Booking/workshop/requests';
  static String confirmBooking(String id) => '/Booking/$id/confirm';
  static String rejectBooking(String id) => '/Booking/$id/reject';

  // Job
  static const String workshopJobs = '/Job/workshop';
  static const String myJobs = '/Job/my';
  static String job(String id) => '/Job/$id';
  static String jobStatus(String id) => '/Job/$id/status';
  static String jobNotes(String id) => '/Job/$id/notes';

  // Review
  static const String reviews = '/Review';
  static String review(String id) => '/Review/$id';
  static const String myReviews = '/Review/my';
  static String workshopReviews(String workshopId) =>
      '/Review/workshop/$workshopId';
  static String reviewReply(String id) => '/Review/$id/reply';

  // Favorite Workshop
  static const String favoriteWorkshops = '/FavoriteWorkshop';
  static String favoriteWorkshop(String workshopId) =>
      '/FavoriteWorkshop/$workshopId';

  // Notification
  static const String notifications = '/Notification';
  static String notification(String id) => '/Notification/$id';
  static String notificationRead(String id) => '/Notification/$id/read';
  static const String notificationReadAll = '/Notification/read-all';

  // Support Ticket
  static const String supportTickets = '/SupportTicket';
  static String supportTicket(String id) => '/SupportTicket/$id';

  // Announcement
  static const String announcements = '/Announcement';
  static const String myAnnouncements = '/Announcement/mine';
  static String myAnnouncement(String id) => '/Announcement/mine/$id';

  // Config
  static const String config = '/Config';

  // Subscription
  static const String subscriptionPlans = '/Subscription/plans';
  static const String mySubscription = '/Subscription/my';
  static const String subscribe = '/Subscription/subscribe';
  static const String cancelSubscription = '/Subscription/cancel';
  static const String subscriptionTransactions = '/Subscription/transactions';
  static const String subscriptionFeatures = '/Subscription/features';

  // Payment
  static const String paymentMethods = '/Payment/methods';
  static String paymentMethod(String id) => '/Payment/methods/$id';
  static const String paymentMethodSetup = '/Payment/methods/setup';
  static String paymentMethodSetDefault(String id) =>
      '/Payment/methods/$id/default';

  // Custom-scheme URLs the in-app checkout WebView watches for to detect
  // completion. Must match the backend's Stripe:SuccessUrl/Stripe:CancelUrl
  // config for this to work end-to-end.
  static const String paymentSuccessUrl = 'warsha://payment/success';
  static const String paymentCancelUrl = 'warsha://payment/cancel';

  // Dashboard
  static const String customerDashboard = '/Dashboard/customer';
  static const String workshopDashboard = '/Dashboard/workshop';

  // AI
  static const String aiAsk = '/Ai/ask';
  static const String aiConversations = '/Ai/conversations';
  static String aiConversation(String id) => '/Ai/conversations/$id';

  // Lookup
  static const String brands = '/Lookup/brands';
  static String brandModels(String brandId) => '/Lookup/brands/$brandId/models';
  static const String transmissionTypes = '/Lookup/transmission-types';
  static const String colors = '/Lookup/colors';
  static const String serviceCategories = '/Lookup/service-categories';
  static const String services = '/Lookup/services';
  static const String reminderTypes = '/Lookup/reminder-types';
  static const String landlineAreaCodes = '/Lookup/landline-area-codes';

  // Admin - Workshop Management
  static const String adminWorkshops = '/Admin/workshops';
  static const String adminPendingWorkshops = '/Admin/workshops/pending';
  static String adminApproveWorkshop(String id) =>
      '/Admin/workshops/$id/approve';
  static String adminRejectWorkshop(String id) => '/Admin/workshops/$id/reject';
  static String adminSuspendWorkshop(String id) =>
      '/Admin/workshops/$id/suspend';
  static String adminRestoreWorkshop(String id) =>
      '/Admin/workshops/$id/restore';
  static const String adminPendingUpdates = '/Admin/workshops/pending-updates';
  static String adminApproveUpdate(String id) =>
      '/Admin/workshops/pending-updates/$id/approve';
  static String adminRejectUpdate(String id) =>
      '/Admin/workshops/pending-updates/$id/reject';

  // Admin - User Management
  static const String adminUsers = '/Admin/users';
  static String adminDisableUser(String id) => '/Admin/users/$id/disable';
  static String adminEnableUser(String id) => '/Admin/users/$id/enable';

  // Admin - Review Moderation
  static String adminDeleteReview(String id) => '/Admin/reviews/$id';

  // Admin - Broadcast
  static const String adminBroadcast = '/Admin/notifications/broadcast';

  // Admin - Lookup CRUD
  static const String adminBrands = '/Admin/brands';
  static String adminBrand(String id) => '/Admin/brands/$id';
  static String adminBrandModels(String brandId) =>
      '/Admin/brands/$brandId/models';
  static String adminModel(String id) => '/Admin/models/$id';
  static const String adminTransmissionTypes = '/Admin/transmission-types';
  static String adminTransmissionType(String id) =>
      '/Admin/transmission-types/$id';
  static const String adminColors = '/Admin/colors';
  static String adminColor(String id) => '/Admin/colors/$id';
  static const String adminServiceCategories = '/Admin/service-categories';
  static String adminServiceCategory(String id) =>
      '/Admin/service-categories/$id';
  static const String adminServices = '/Admin/services';
  static String adminService(String id) => '/Admin/services/$id';
  static const String adminReminderTypes = '/Admin/reminder-types';
  static String adminReminderType(String id) => '/Admin/reminder-types/$id';
}
