import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/auth/presentation/screens/login_screen.dart';
import 'package:warsha_app/features/auth/presentation/screens/register_screen.dart';
import 'package:warsha_app/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:warsha_app/core/router/shell_screens.dart';

class AppRouter {
  final AuthBloc authBloc;

  AppRouter({required this.authBloc});

  late final GoRouter router = GoRouter(
    initialLocation: '/onboarding',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isAuthenticated = authState is Authenticated;
      final currentPath = state.matchedLocation;

      final isAuthRoute = currentPath == '/login' ||
          currentPath == '/register' ||
          currentPath == '/onboarding' ||
          currentPath == '/verify-otp';

      if (!isAuthenticated && !isAuthRoute) return '/onboarding';

      if (isAuthenticated && isAuthRoute) {
        final role = (authState).user.role;
        return role == 'WORKSHOP_OWNER'
            ? '/workshop/home'
            : '/customer/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (_, _) =>
            const ScreenPlaceholder(label: 'OTP Verification'),
      ),

      // Customer shell
      ShellRoute(
        builder: (_, _, child) => CustomerShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/customer/home',
            builder: (_, _) =>
                const ScreenPlaceholder(label: 'Customer Home'),
          ),
          GoRoute(
            path: '/customer/vehicles',
            builder: (_, _) =>
                const ScreenPlaceholder(label: 'Vehicles'),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_, _) =>
                    const ScreenPlaceholder(label: 'Add Vehicle'),
              ),
              GoRoute(
                path: ':id',
                builder: (_, state) => ScreenPlaceholder(
                    label: 'Vehicle ${state.pathParameters['id']}'),
              ),
            ],
          ),
          GoRoute(
            path: '/customer/ai',
            builder: (_, _) =>
                const ScreenPlaceholder(label: 'AI Chat'),
          ),
          GoRoute(
            path: '/customer/profile',
            builder: (_, _) =>
                const ScreenPlaceholder(label: 'Profile'),
          ),
        ],
      ),

      // Customer non-shell routes
      GoRoute(
        path: '/customer/workshops/search',
        builder: (_, _) =>
            const ScreenPlaceholder(label: 'Search Workshops'),
      ),
      GoRoute(
        path: '/customer/workshops/nearby',
        builder: (_, _) =>
            const ScreenPlaceholder(label: 'Nearby Workshops'),
      ),
      GoRoute(
        path: '/customer/workshops/:id',
        builder: (_, state) => ScreenPlaceholder(
            label: 'Workshop ${state.pathParameters['id']}'),
      ),
      GoRoute(
        path: '/customer/bookings/:id',
        builder: (_, state) => ScreenPlaceholder(
            label: 'Booking ${state.pathParameters['id']}'),
      ),
      GoRoute(
        path: '/customer/notifications',
        builder: (_, _) =>
            const ScreenPlaceholder(label: 'Notifications'),
      ),
      GoRoute(
        path: '/customer/reviews',
        builder: (_, _) =>
            const ScreenPlaceholder(label: 'My Reviews'),
      ),

      // Workshop owner shell
      ShellRoute(
        builder: (_, _, child) => WorkshopShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/workshop/home',
            builder: (_, _) =>
                const ScreenPlaceholder(label: 'Workshop Home'),
          ),
          GoRoute(
            path: '/workshop/requests',
            builder: (_, _) =>
                const ScreenPlaceholder(label: 'Booking Requests'),
          ),
          GoRoute(
            path: '/workshop/jobs',
            builder: (_, _) =>
                const ScreenPlaceholder(label: 'Jobs'),
          ),
          GoRoute(
            path: '/workshop/profile',
            builder: (_, _) =>
                const ScreenPlaceholder(label: 'Profile'),
          ),
        ],
      ),

      // Workshop non-shell routes
      GoRoute(
        path: '/workshop/setup',
        builder: (_, _) =>
            const ScreenPlaceholder(label: 'Workshop Setup'),
      ),
      GoRoute(
        path: '/workshop/jobs/:id',
        builder: (_, state) => ScreenPlaceholder(
            label: 'Job ${state.pathParameters['id']}'),
      ),
      GoRoute(
        path: '/workshop/bookings/:id',
        builder: (_, state) => ScreenPlaceholder(
            label: 'Booking ${state.pathParameters['id']}'),
      ),
      GoRoute(
        path: '/workshop/notifications',
        builder: (_, _) =>
            const ScreenPlaceholder(label: 'Notifications'),
      ),
      GoRoute(
        path: '/workshop/reviews',
        builder: (_, _) =>
            const ScreenPlaceholder(label: 'Workshop Reviews'),
      ),
      GoRoute(
        path: '/workshop/working-hours',
        builder: (_, _) =>
            const ScreenPlaceholder(label: 'Working Hours'),
      ),
    ],
  );
}

class ScreenPlaceholder extends StatelessWidget {
  final String label;
  const ScreenPlaceholder({super.key, required this.label});

  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text(label)));
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}
