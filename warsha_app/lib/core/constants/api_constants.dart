class ApiConstants {
  static const String baseUrl =
      'https://disciplined-joy-production-ba6b.up.railway.app/api';

  // Auth
  static const String register = '/Auth/register';
  static const String login = '/Auth/login';
  static const String refresh = '/Auth/refresh';
  static const String logout = '/Auth/logout';
  static const String logoutAll = '/Auth/logout-all';
  static const String changePassword = '/Auth/change-password';

  // User
  static const String userMe = '/User/me';
  static const String userProfile = '/User/profile';
  static const String userAccount = '/User/account';

  // Lookup
  static const String brands = '/Lookup/brands';
  static String brandModels(String brandId) => '/Lookup/brands/$brandId/models';
  static const String fuelTypes = '/Lookup/fuel-types';
  static const String transmissionTypes = '/Lookup/transmission-types';
  static const String colors = '/Lookup/colors';
  static const String serviceCategories = '/Lookup/service-categories';
  static const String services = '/Lookup/services';
  static const String reminderTypes = '/Lookup/reminder-types';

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
  static const String reviewsEndpoint = '/Review';
  static String review(String id) => '/Review/$id';
  static const String myReviews = '/Review/my';
  static String workshopReviews(String workshopId) =>
      '/Review/workshop/$workshopId';
  static String reviewReply(String id) => '/Review/$id/reply';

  // Notification
  static const String notifications = '/Notification';
  static String notification(String id) => '/Notification/$id';
  static String notificationRead(String id) => '/Notification/$id/read';
  static const String notificationReadAll = '/Notification/read-all';

  // Dashboard
  static const String customerDashboard = '/Dashboard/customer';
  static const String workshopDashboard = '/Dashboard/workshop';

  // AI
  static const String aiAsk = '/Ai/ask';
  static const String aiConversations = '/Ai/conversations';
  static String aiConversation(String id) => '/Ai/conversations/$id';
}
