import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/core/realtime/lookup_realtime_sync_service.dart';
import 'package:warsha_app/core/storage/secure_storage.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:warsha_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/lookup/data/datasources/lookup_remote_data_source.dart';
import 'package:warsha_app/features/lookup/data/repositories/lookup_repository_impl.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/user/data/datasources/user_remote_data_source.dart';
import 'package:warsha_app/features/user/data/repositories/user_repository_impl.dart';
import 'package:warsha_app/features/user/presentation/bloc/user_cubit.dart';
import 'package:warsha_app/features/vehicle/data/datasources/vehicle_remote_data_source.dart';
import 'package:warsha_app/features/vehicle/data/repositories/vehicle_repository.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_detail_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_form_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/features/workshop/data/datasources/workshop_remote_data_source.dart';
import 'package:warsha_app/features/workshop/data/repositories/workshop_repository.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_detail_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_search_cubit.dart';
import 'package:warsha_app/features/subscription/data/datasources/subscription_remote_data_source.dart';
import 'package:warsha_app/features/subscription/data/repositories/subscription_repository.dart';
import 'package:warsha_app/features/subscription/data/services/iap_service.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';
import 'package:warsha_app/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:warsha_app/features/booking/data/repositories/booking_repository.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_detail_cubit.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_list_cubit.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_requests_cubit.dart';
import 'package:warsha_app/features/booking/presentation/bloc/create_booking_cubit.dart';
import 'package:warsha_app/features/job/data/datasources/job_remote_data_source.dart';
import 'package:warsha_app/features/job/data/repositories/job_repository.dart';
import 'package:warsha_app/features/job/presentation/bloc/job_detail_cubit.dart';
import 'package:warsha_app/features/job/presentation/bloc/job_list_cubit.dart';
import 'package:warsha_app/features/review/data/datasources/review_remote_data_source.dart';
import 'package:warsha_app/features/review/data/repositories/review_repository.dart';
import 'package:warsha_app/features/review/presentation/bloc/review_cubit.dart';
import 'package:warsha_app/features/notification/data/datasources/notification_remote_data_source.dart';
import 'package:warsha_app/features/notification/data/repositories/notification_repository.dart';
import 'package:warsha_app/features/notification/presentation/bloc/notification_cubit.dart';
import 'package:warsha_app/features/support/data/datasources/support_ticket_remote_data_source.dart';
import 'package:warsha_app/features/support/data/repositories/support_ticket_repository.dart';
import 'package:warsha_app/features/support/presentation/bloc/support_ticket_cubit.dart';
import 'package:warsha_app/features/support/presentation/bloc/support_ticket_detail_cubit.dart';
import 'package:warsha_app/features/announcement/data/datasources/announcement_remote_data_source.dart';
import 'package:warsha_app/features/announcement/data/repositories/announcement_repository.dart';
import 'package:warsha_app/features/announcement/presentation/bloc/announcement_cubit.dart';
import 'package:warsha_app/features/announcement/presentation/bloc/owner_promotions_cubit.dart';
import 'package:warsha_app/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:warsha_app/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:warsha_app/features/export/data/datasources/export_remote_data_source.dart';
import 'package:warsha_app/features/export/data/repositories/export_repository.dart';
import 'package:warsha_app/features/dashboard/presentation/bloc/customer_dashboard_cubit.dart';
import 'package:warsha_app/features/ai/data/datasources/ai_remote_data_source.dart';
import 'package:warsha_app/features/ai/data/repositories/ai_repository.dart';
import 'package:warsha_app/features/ai/presentation/bloc/ai_conversations_cubit.dart';
import 'package:warsha_app/features/ai/presentation/bloc/ai_chat_cubit.dart';
import 'package:warsha_app/features/admin/data/datasources/admin_remote_data_source.dart';
import 'package:warsha_app/features/admin/data/repositories/admin_repository.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_broadcast_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_lookups_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_pending_approvals_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_pending_updates_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_reviews_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_users_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_workshops_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // â”€â”€ External â”€â”€
  final sharedPrefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPrefs);

  // â”€â”€ Core â”€â”€
  sl.registerLazySingleton(() => SecureStorage());
  sl.registerLazySingleton(() => DioClient(secureStorage: sl()));
  sl.registerLazySingleton(() => DomainRefreshNotifier());

  // â”€â”€ Auth â”€â”€
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => AuthRepository(remoteDataSource: sl()));
  sl.registerFactory(() => AuthBloc(authRepository: sl(), secureStorage: sl()));

  // â”€â”€ User â”€â”€
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => UserRepository(remoteDataSource: sl()));
  sl.registerFactory(
    () => UserCubit(userRepository: sl(), refreshNotifier: sl()),
  );

  // â”€â”€ Lookup â”€â”€
  sl.registerLazySingleton<LookupRemoteDataSource>(
    () => LookupRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => LookupRepository(remoteDataSource: sl()));
  sl.registerLazySingleton(() => LookupCubit(lookupRepository: sl()));
  sl.registerLazySingleton(() => LookupRealtimeSyncService(lookupCubit: sl()));

  // â”€â”€ Vehicle â”€â”€
  sl.registerLazySingleton<VehicleRemoteDataSource>(
    () => VehicleRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => VehicleRepository(remoteDataSource: sl()));
  sl.registerFactory(() => VehicleListCubit(vehicleRepository: sl()));
  sl.registerFactory(
    () => VehicleDetailCubit(vehicleRepository: sl(), refreshNotifier: sl()),
  );
  sl.registerFactory(
    () => VehicleFormCubit(vehicleRepository: sl(), refreshNotifier: sl()),
  );

  // â”€â”€ Workshop â”€â”€
  sl.registerLazySingleton<WorkshopRemoteDataSource>(
    () => WorkshopRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => WorkshopRepository(remoteDataSource: sl()));
  sl.registerFactory(() => WorkshopSearchCubit(workshopRepository: sl()));
  sl.registerFactory(() => WorkshopDetailCubit(workshopRepository: sl()));
  sl.registerFactory(
    () => MyWorkshopCubit(workshopRepository: sl(), refreshNotifier: sl()),
  );

  // â”€â”€ Booking â”€â”€
  sl.registerLazySingleton<BookingRemoteDataSource>(
    () => BookingRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => BookingRepository(remoteDataSource: sl()));
  sl.registerFactory(
    () => BookingListCubit(bookingRepository: sl(), refreshNotifier: sl()),
  );
  sl.registerFactory(() => BookingDetailCubit(bookingRepository: sl()));
  sl.registerFactory(
    () => CreateBookingCubit(bookingRepository: sl(), refreshNotifier: sl()),
  );
  sl.registerFactory(() => BookingRequestsCubit(bookingRepository: sl()));

  // â”€â”€ Job â”€â”€
  sl.registerLazySingleton<JobRemoteDataSource>(
    () => JobRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => JobRepository(remoteDataSource: sl()));
  sl.registerFactory(() => JobListCubit(jobRepository: sl()));
  sl.registerFactory(() => JobDetailCubit(jobRepository: sl()));

  // â”€â”€ Review â”€â”€
  sl.registerLazySingleton<ReviewRemoteDataSource>(
    () => ReviewRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => ReviewRepository(remoteDataSource: sl()));
  sl.registerFactory(() => ReviewCubit(reviewRepository: sl()));

  // â”€â”€ Notification â”€â”€
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(
    () => NotificationRepository(remoteDataSource: sl()),
  );
  sl.registerFactory(
    () =>
        NotificationCubit(notificationRepository: sl(), refreshNotifier: sl()),
  );

  // â”€â”€ Support Ticket â”€â”€
  sl.registerLazySingleton<SupportTicketRemoteDataSource>(
    () => SupportTicketRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(
    () => SupportTicketRepository(remoteDataSource: sl()),
  );
  sl.registerFactory(
    () => SupportTicketCubit(
      supportTicketRepository: sl(),
      refreshNotifier: sl(),
    ),
  );
  sl.registerFactory(
    () => SupportTicketDetailCubit(
      supportTicketRepository: sl(),
      refreshNotifier: sl(),
    ),
  );

  // â”€â”€ Announcement â”€â”€
  sl.registerLazySingleton<AnnouncementRemoteDataSource>(
    () => AnnouncementRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(
    () => AnnouncementRepository(remoteDataSource: sl()),
  );
  sl.registerFactory(() => AnnouncementCubit(announcementRepository: sl()));
  sl.registerFactory(() => OwnerPromotionsCubit(announcementRepository: sl()));

  // â”€â”€ Dashboard â”€â”€
  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => DashboardRepository(remoteDataSource: sl()));
  sl.registerFactory(() => CustomerDashboardCubit(dashboardRepository: sl()));

  // â”€â”€ Export â”€â”€
  sl.registerLazySingleton<ExportRemoteDataSource>(
    () => ExportRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => ExportRepository(remoteDataSource: sl()));

  // â”€â”€ AI â”€â”€
  sl.registerLazySingleton<AiRemoteDataSource>(
    () => AiRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => AiRepository(remoteDataSource: sl()));
  sl.registerFactory(() => AiConversationsCubit(aiRepository: sl()));
  sl.registerFactory(() => AiChatCubit(aiRepository: sl()));

  // â”€â”€ Admin â”€â”€
  sl.registerLazySingleton<AdminRemoteDataSource>(
    () => AdminRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(() => AdminRepository(remoteDataSource: sl()));
  sl.registerFactory(() => AdminUsersCubit(adminRepository: sl()));
  sl.registerFactory(() => AdminWorkshopsCubit(adminRepository: sl()));
  sl.registerFactory(() => AdminPendingApprovalsCubit(adminRepository: sl()));
  sl.registerFactory(() => AdminPendingUpdatesCubit(adminRepository: sl()));
  sl.registerFactory(
    () => AdminReviewsCubit(adminRepository: sl(), reviewRepository: sl()),
  );
  sl.registerFactory(
    () => AdminLookupsCubit(adminRepository: sl(), lookupRepository: sl()),
  );
  sl.registerFactory(() => AdminBroadcastCubit(adminRepository: sl()));

  // â”€â”€ Subscription â”€â”€
  sl.registerLazySingleton<SubscriptionRemoteDataSource>(
    () => SubscriptionRemoteDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton(
    () => SubscriptionRepository(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => IapService());
  sl.registerFactory(
    () => SubscriptionCubit(subscriptionRepository: sl(), iapService: sl()),
  );
}
