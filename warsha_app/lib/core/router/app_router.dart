import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/router/route_observer.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/user/presentation/bloc/user_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_detail_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_form_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_search_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_detail_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_detail_cubit.dart';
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
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';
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
import 'package:warsha_app/features/customer/presentation/screens/settings_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/edit_profile_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/change_password_screen.dart';
import 'package:warsha_app/features/customer/presentation/screens/delete_account_screen.dart';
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
import 'package:warsha_app/features/workshop/presentation/screens/manage_branches_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/booking_requests_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/workshop_jobs_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/job_detail_owner_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/reviews_reply_screen.dart';
import 'package:warsha_app/features/workshop/presentation/screens/owner_promotions_screen.dart';
import 'package:warsha_app/features/announcement/presentation/bloc/owner_promotions_cubit.dart';
import 'package:warsha_app/features/announcement/presentation/bloc/announcement_cubit.dart';
import 'package:warsha_app/features/legal/presentation/screens/terms_screen.dart';
import 'package:warsha_app/features/subscription/presentation/screens/subscription_plans_screen.dart';
import 'package:warsha_app/features/subscription/presentation/screens/my_subscription_screen.dart';
import 'package:warsha_app/features/legal/presentation/screens/privacy_screen.dart';
import 'package:warsha_app/features/support/presentation/bloc/support_ticket_cubit.dart';
import 'package:warsha_app/features/support/presentation/bloc/support_ticket_detail_cubit.dart';
import 'package:warsha_app/features/support/presentation/screens/account_disabled_screen.dart';
import 'package:warsha_app/features/support/presentation/screens/contact_us_screen.dart';
import 'package:warsha_app/features/support/presentation/screens/my_tickets_screen.dart';
import 'package:warsha_app/features/support/presentation/screens/ticket_detail_screen.dart';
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
    observers: [appRouteObserver],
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
          currentPath == '/splash' ||
          currentPath == '/account-disabled';

      if (authState is OtpRequired && currentPath != '/verify-otp') {
        return '/verify-otp';
      }

      if (!isAuthenticated && !isAuthRoute) {
        final completedOnboarding =
            sl<SharedPreferences>().getBool(AppConstants.onboardingKey) ??
            false;
        return completedOnboarding ? '/login' : '/onboarding';
      }

      if (isAuthenticated && isAuthRoute) {
        final role = (authState).user.role;
        if (role == 'ADMIN') return '/admin/home';
        return role == 'WORKSHOP_OWNER' ? '/workshop/home' : '/customer/home';
      }

      return null;
    },
    routes: [
      // â”€â”€ Auth â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/language-select',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const LanguageSelectionScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (_, state) => _slideFadePage(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: '/reset-password',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const ResetPasswordScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: '/verify-otp',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const OtpVerificationScreen()),
      ),

      // â”€â”€ Customer shell â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      ShellRoute(
        builder: (_, state, child) =>
            CustomerShellScreen(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/customer/home',
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => sl<CustomerDashboardCubit>()..loadDashboard(),
                ),
                BlocProvider(
                  create: (_) => sl<VehicleListCubit>()..loadVehicles(),
                ),
                BlocProvider(
                  create: (_) => sl<BookingListCubit>()..loadMyBookings(),
                ),
              ],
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
                pageBuilder: (_, state) => _slideFadePage(
                  state,
                  BlocProvider(
                    create: (_) => sl<VehicleFormCubit>(),
                    child: const AddEditVehicleScreen(),
                  ),
                ),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (_, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return _slideFadePage(
                    state,
                    BlocProvider(
                      create: (_) => sl<VehicleDetailCubit>()..loadVehicle(id),
                      child: const VehicleDetailScreen(),
                    ),
                  );
                },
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
                path: 'new',
                pageBuilder: (_, state) => _slideFadePage(
                  state,
                  MultiBlocProvider(
                    providers: [
                      BlocProvider(create: (_) => sl<AiChatCubit>()),
                      BlocProvider(
                        create: (_) => sl<VehicleListCubit>()..loadVehicles(),
                      ),
                      BlocProvider(
                        create: (_) =>
                            sl<SubscriptionCubit>()..loadAll('CUSTOMER'),
                      ),
                    ],
                    child: const AiChatScreen(),
                  ),
                ),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (_, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return _slideFadePage(
                    state,
                    MultiBlocProvider(
                      providers: [
                        BlocProvider(
                          create: (_) =>
                              sl<AiChatCubit>()..loadConversation(id),
                        ),
                        BlocProvider(
                          create: (_) =>
                              sl<SubscriptionCubit>()..loadAll('CUSTOMER'),
                        ),
                      ],
                      child: const AiChatScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/customer/bookings',
            builder: (_, _) => BlocProvider(
              create: (_) => sl<BookingListCubit>()..loadMyBookings(),
              child: const MyBookingsScreen(),
            ),
          ),
          GoRoute(
            path: '/customer/workshops',
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => sl<WorkshopSearchCubit>()),
                BlocProvider(
                  create: (_) => sl<VehicleListCubit>()..loadVehicles(),
                ),
              ],
              child: const WorkshopSearchScreen(),
            ),
          ),
        ],
      ),

      // â”€â”€ Customer non-shell routes â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      GoRoute(
        path: '/customer/settings',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const SettingsScreen()),
      ),
      GoRoute(
        path: '/customer/profile',
        pageBuilder: (_, state) => _opaqueSlidePage(
          state,
          BlocProvider(
            create: (_) => sl<UserCubit>()..loadUser(),
            child: const ProfileScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/customer/profile/edit',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<UserCubit>()..loadUser(),
            child: const EditProfileScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/customer/profile/change-password',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const ChangePasswordScreen()),
      ),
      GoRoute(
        path: '/customer/profile/delete-account',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<UserCubit>(),
            child: const DeleteAccountScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/customer/workshops/search',
        redirect: (_, _) => '/customer/workshops',
      ),
      GoRoute(
        path: '/customer/workshops/:id',
        pageBuilder: (_, state) {
          final id = state.pathParameters['id'] ?? '';
          return _slideFadePage(
            state,
            MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => sl<WorkshopDetailCubit>()..loadWorkshop(id),
                ),
                BlocProvider(
                  create: (_) =>
                      sl<AnnouncementCubit>()..loadWorkshopPromotions(id),
                ),
              ],
              child: WorkshopDetailScreen(workshopId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/customer/bookings/create',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<CreateBookingCubit>(),
            child: const CreateBookingScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/customer/bookings/:id',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<BookingDetailCubit>(),
            child: const BookingConfirmationScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/customer/jobs',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<JobListCubit>()..loadMyJobs(),
            child: const MyJobsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/customer/jobs/:id',
        pageBuilder: (_, state) {
          final id = state.pathParameters['id'] ?? '';
          return _slideFadePage(
            state,
            BlocProvider(
              create: (_) => sl<JobDetailCubit>()..loadJob(id),
              child: const JobDetailScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/customer/notifications',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<NotificationCubit>()..loadNotifications(),
            child: const NotificationScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/customer/reviews/write',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<ReviewCubit>(),
            child: const WriteReviewScreen(),
          ),
        ),
      ),

      // â”€â”€ Workshop owner shell â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      ShellRoute(
        builder: (_, _, child) => WorkshopShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/workshop/home',
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => sl<MyWorkshopCubit>()..loadMyWorkshop(),
                ),
                BlocProvider(
                  create: (_) => sl<NotificationCubit>()..loadNotifications(),
                ),
              ],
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
            builder: (_, _) => BlocProvider(
              create: (_) => sl<UserCubit>()..loadUser(),
              child: const ProfileScreen(),
            ),
          ),
        ],
      ),

      // â”€â”€ Workshop non-shell routes â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      GoRoute(
        path: '/workshop/setup',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<MyWorkshopCubit>()..loadMyWorkshop(),
            child: const EditWorkshopScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/workshop/jobs/:id',
        pageBuilder: (_, state) {
          final id = state.pathParameters['id'] ?? '';
          return _slideFadePage(
            state,
            BlocProvider(
              create: (_) => sl<JobDetailCubit>()..loadJob(id),
              child: const JobDetailOwnerScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/workshop/notifications',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<NotificationCubit>()..loadNotifications(),
            child: const NotificationScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/workshop/reviews',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => sl<MyWorkshopCubit>()..loadMyWorkshop(),
              ),
              BlocProvider(create: (_) => sl<ReviewCubit>()),
            ],
            child: const ReviewsReplyScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/workshop/working-hours',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const WorkingHoursScreen()),
      ),
      GoRoute(
        path: '/workshop/branches',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const ManageBranchesScreen()),
      ),
      GoRoute(
        path: '/workshop/promotions',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<OwnerPromotionsCubit>(),
            child: const OwnerPromotionsScreen(),
          ),
        ),
      ),

      // â”€â”€ Admin shell â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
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

      // â”€â”€ Admin non-shell routes â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      GoRoute(
        path: '/admin/approvals',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<AdminPendingApprovalsCubit>()..loadPending(),
            child: const PendingApprovalsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/admin/updates',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<AdminPendingUpdatesCubit>()..loadUpdates(),
            child: const PendingUpdatesScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/admin/lookups/brands',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<AdminLookupsCubit>()..loadBrands(),
            child: const BrandModelsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/admin/lookups/colors',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<AdminLookupsCubit>()..loadColors(),
            child: const ColorsLookupScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/admin/lookups/services',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<AdminLookupsCubit>()..loadServices(),
            child: const ServicesScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/admin/reviews',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<AdminReviewsCubit>(),
            child: const ReviewsModerationScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/admin/notifications',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<AdminBroadcastCubit>(),
            child: const BroadcastNotificationScreen(),
          ),
        ),
      ),

      // â”€â”€ Legal â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      GoRoute(
        path: '/legal/terms',
        pageBuilder: (_, state) => _slideFadePage(state, const TermsScreen()),
      ),
      GoRoute(
        path: '/legal/privacy',
        pageBuilder: (_, state) => _slideFadePage(state, const PrivacyScreen()),
      ),

      // â”€â”€ Support â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      GoRoute(
        path: '/support/contact',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<SupportTicketCubit>(),
            child: const ContactUsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/support/tickets',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<SupportTicketCubit>(),
            child: const MyTicketsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/support/tickets/:id',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<SupportTicketDetailCubit>(),
            child: TicketDetailScreen(ticketId: state.pathParameters['id']!),
          ),
        ),
      ),
      GoRoute(
        path: '/account-disabled',
        pageBuilder: (_, state) =>
            _slideFadePage(state, const AccountDisabledScreen()),
      ),

      // â”€â”€ Subscription â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      GoRoute(
        path: '/subscription/plans',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<SubscriptionCubit>(),
            child: const SubscriptionPlansScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/subscription/my',
        pageBuilder: (_, state) => _slideFadePage(
          state,
          BlocProvider(
            create: (_) => sl<SubscriptionCubit>(),
            child: const MySubscriptionScreen(),
          ),
        ),
      ),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _sub;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

Page<void> _slideFadePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
          child: child,
        ),
      ),
    );

/// Slides a page over an opaque surface so the previous route never shows
/// through while the destination is entering.
Page<void> _opaqueSlidePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      opaque: true,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (context, animation, _, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        );

        return ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
