import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/user/presentation/bloc/user_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_detail_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_form_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_search_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_detail_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_list_cubit.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_requests_cubit.dart';
import 'package:warsha_app/features/booking/presentation/bloc/create_booking_cubit.dart';
import 'package:warsha_app/features/job/presentation/bloc/job_detail_cubit.dart';
import 'package:warsha_app/features/job/presentation/bloc/job_list_cubit.dart';
import 'package:warsha_app/features/review/presentation/bloc/review_cubit.dart';
import 'package:warsha_app/features/notification/presentation/bloc/notification_cubit.dart';
import 'package:warsha_app/features/dashboard/presentation/bloc/customer_dashboard_cubit.dart';
import 'package:warsha_app/features/ai/presentation/bloc/ai_conversations_cubit.dart';
import 'package:warsha_app/features/ai/presentation/bloc/ai_chat_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_users_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_workshops_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_pending_approvals_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_pending_updates_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_lookups_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_reviews_cubit.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_broadcast_cubit.dart';
import 'package:warsha_app/injection_container.dart';
import 'package:warsha_app/features/auth/presentation/screens/login_screen.dart';
import 'package:warsha_app/features/auth/presentation/screens/register_screen.dart';
import 'package:warsha_app/features/auth/presentation/screens/language_selection_screen.dart';
import 'package:warsha_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:warsha_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:warsha_app/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:warsha_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:warsha_app/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/customer_dashboard_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/my_vehicles_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/add_edit_vehicle_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/vehicle_detail_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/ai_conversations_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/ai_chat_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/profile_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/edit_profile_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/change_password_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/notification_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/workshop_search_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/workshop_detail_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/create_booking_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/booking_confirmation_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/my_bookings_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/my_jobs_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/job_detail_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/write_review_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/owner_dashboard_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/edit_workshop_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/working_hours_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/booking_requests_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/workshop_jobs_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/job_detail_owner_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/reviews_reply_screen.dart';
import 'package:warsha_app/features/legal/presentation/screens/terms_screen.dart';
import 'package:warsha_app/features/legal/presentation/screens/privacy_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/users_management_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/workshops_management_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/pending_approvals_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/pending_updates_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/lookups_hub_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/brand_models_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/colors_lookup_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/services_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/reviews_moderation_screen.dart';
import 'package:warsha_app/features/admin/presentation/screens/broadcast_notification_screen.dart';
import 'package:warsha_app/core/router/shell_screens.dart';

class AppRouter {
  final AuthBloc authBloc;

  AppRouter({required this.authBloc});

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isAuthenticated = authState is Authenticated;
      final currentPath = state.matchedLocation;

      final isAuthRoute =
          currentPath == '/login' ||
          currentPath == '/register' ||
          currentPath == '/language-select' ||
          currentPath == '/forgot-password' ||
          currentPath == '/reset-password' ||
          currentPath == '/onboarding' ||
          currentPath == '/verify-otp' ||
          currentPath == '/splash';

      if (authState is OtpRequired && currentPath != '/verify-otp') {
        return '/verify-otp';
      }

      if (!isAuthenticated && !isAuthRoute) return '/onboarding';

      if (isAuthenticated && isAuthRoute) {
        final role = (authState).user.role;
        if (role == 'ADMIN') return '/admin/home';
        return role == 'WORKSHOP_OWNER' ? '/workshop/home' : '/customer/home';
      }

      return null;
    },
    routes: [
      // ── Auth ──────────────────────────────────────────────────────
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/language-select',
        builder: (_, _) => const LanguageSelectionScreen(),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: '/verify-otp',
        builder: (_, _) => const OtpVerificationScreen(),
      ),

      // ── Customer shell ────────────────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => CustomerShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/customer/home',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<CustomerDashboardCubit>()..loadDashboard(),
              child: const DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/customer/vehicles',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<VehicleListCubit>()..loadVehicles(),
              child: const MyVehiclesScreen(),
            ),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_, _) => BlocProvider(
                  create: (_) => sl<VehicleFormCubit>(),
                  child: const AddEditVehicleScreen(),
                ),
              ),
              GoRoute(
                path: ':id',
                builder: (_, state) => BlocProvider(
                  create: (_) =>
                      sl<VehicleDetailCubit>()
                        ..loadVehicle(state.pathParameters['id']!),
                  child: const VehicleDetailScreen(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/customer/ai',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<AiConversationsCubit>()..loadConversations(),
              child: const AiConversationsScreen(),
            ),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => BlocProvider(
                  create: (_) =>
                      sl<AiChatCubit>()
                        ..loadConversation(state.pathParameters['id']!),
                  child: const AiChatScreen(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/customer/profile',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<UserCubit>()..loadUser(),
              child: const ProfileScreen(),
            ),
          ),
        ],
      ),

      // ── Customer non-shell routes ─────────────────────────────────
      GoRoute(
        path: '/customer/profile/edit',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<UserCubit>()..loadUser(),
          child: const EditProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/customer/profile/change-password',
        builder: (_, _) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/customer/workshops/search',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<WorkshopSearchCubit>(),
          child: const WorkshopSearchScreen(),
        ),
      ),
      GoRoute(
        path: '/customer/workshops/:id',
        builder: (_, state) => BlocProvider(
          create: (_) =>
              sl<WorkshopDetailCubit>()
                ..loadWorkshop(state.pathParameters['id']!),
          child: const WorkshopDetailScreen(),
        ),
      ),
      GoRoute(
        path: '/customer/bookings',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<BookingListCubit>()..loadMyBookings(),
          child: const MyBookingsScreen(),
        ),
      ),
      GoRoute(
        path: '/customer/bookings/create',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<CreateBookingCubit>(),
          child: const CreateBookingScreen(),
        ),
      ),
      GoRoute(
        path: '/customer/bookings/:id',
        builder: (_, _) => const BookingConfirmationScreen(),
      ),
      GoRoute(
        path: '/customer/jobs',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<JobListCubit>()..loadMyJobs(),
          child: const MyJobsScreen(),
        ),
      ),
      GoRoute(
        path: '/customer/jobs/:id',
        builder: (_, state) => BlocProvider(
          create: (_) =>
              sl<JobDetailCubit>()..loadJob(state.pathParameters['id']!),
          child: const JobDetailScreen(),
        ),
      ),
      GoRoute(
        path: '/customer/notifications',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<NotificationCubit>()..loadNotifications(),
          child: const NotificationScreen(),
        ),
      ),
      GoRoute(
        path: '/customer/reviews/write',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<ReviewCubit>(),
          child: const WriteReviewScreen(),
        ),
      ),

      // ── Workshop owner shell ──────────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => WorkshopShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/workshop/home',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<MyWorkshopCubit>()..loadMyWorkshop(),
              child: const OwnerDashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/workshop/requests',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<BookingRequestsCubit>()..loadRequests(),
              child: const BookingRequestsScreen(),
            ),
          ),
          GoRoute(
            path: '/workshop/jobs',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<JobListCubit>()..loadWorkshopJobs(),
              child: const WorkshopJobsScreen(),
            ),
          ),
          GoRoute(
            path: '/workshop/profile',
            builder: (_, _) => const ProfileScreen(),
          ),
        ],
      ),

      // ── Workshop non-shell routes ─────────────────────────────────
      GoRoute(
        path: '/workshop/setup',
        builder: (_, _) => const EditWorkshopScreen(),
      ),
      GoRoute(
        path: '/workshop/jobs/:id',
        builder: (_, state) => BlocProvider(
          create: (_) =>
              sl<JobDetailCubit>()..loadJob(state.pathParameters['id']!),
          child: const JobDetailOwnerScreen(),
        ),
      ),
      GoRoute(
        path: '/workshop/notifications',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<NotificationCubit>()..loadNotifications(),
          child: const NotificationScreen(),
        ),
      ),
      GoRoute(
        path: '/workshop/reviews',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<ReviewCubit>(),
          child: const ReviewsReplyScreen(),
        ),
      ),
      GoRoute(
        path: '/workshop/working-hours',
        builder: (_, _) => const WorkingHoursScreen(),
      ),

      // ── Admin shell ───────────────────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => AdminShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/admin/home',
            builder: (_, _) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/users',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<AdminUsersCubit>()..loadUsers(),
              child: const UsersManagementScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/workshops',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<AdminWorkshopsCubit>()..loadWorkshops(),
              child: const WorkshopsManagementScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/lookups',
            builder: (_, _) => const LookupsHubScreen(),
          ),
        ],
      ),

      // ── Admin non-shell routes ────────────────────────────────────
      GoRoute(
        path: '/admin/approvals',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<AdminPendingApprovalsCubit>()..loadPending(),
          child: const PendingApprovalsScreen(),
        ),
      ),
      GoRoute(
        path: '/admin/updates',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<AdminPendingUpdatesCubit>()..loadUpdates(),
          child: const PendingUpdatesScreen(),
        ),
      ),
      GoRoute(
        path: '/admin/lookups/brands',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<AdminLookupsCubit>()..loadBrands(),
          child: const BrandModelsScreen(),
        ),
      ),
      GoRoute(
        path: '/admin/lookups/colors',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<AdminLookupsCubit>()..loadColors(),
          child: const ColorsLookupScreen(),
        ),
      ),
      GoRoute(
        path: '/admin/lookups/services',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<AdminLookupsCubit>()..loadServices(),
          child: const ServicesScreen(),
        ),
      ),
      GoRoute(
        path: '/admin/reviews',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<AdminReviewsCubit>(),
          child: const ReviewsModerationScreen(),
        ),
      ),
      GoRoute(
        path: '/admin/notifications',
        builder: (_, _) => BlocProvider(
          create: (_) => sl<AdminBroadcastCubit>(),
          child: const BroadcastNotificationScreen(),
        ),
      ),

      // ── Legal ─────────────────────────────────────────────────────
      GoRoute(path: '/legal/terms', builder: (_, _) => const TermsScreen()),
      GoRoute(path: '/legal/privacy', builder: (_, _) => const PrivacyScreen()),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}
