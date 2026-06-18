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
          currentPath == '/onboarding';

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
      // Customer shell
      ShellRoute(
        builder: (_, _, child) => CustomerShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/customer/home',
            builder: (_, _) => const Placeholder(child: Text('Customer Home')),
          ),
          GoRoute(
            path: '/customer/vehicles',
            builder: (_, _) => const Placeholder(child: Text('Vehicles')),
          ),
          GoRoute(
            path: '/customer/ai',
            builder: (_, _) => const Placeholder(child: Text('AI Chat')),
          ),
          GoRoute(
            path: '/customer/profile',
            builder: (_, _) => const Placeholder(child: Text('Profile')),
          ),
        ],
      ),
      // Workshop owner shell
      ShellRoute(
        builder: (_, _, child) => WorkshopShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/workshop/home',
            builder: (_, _) => const Placeholder(child: Text('Workshop Home')),
          ),
          GoRoute(
            path: '/workshop/requests',
            builder: (_, _) =>
                const Placeholder(child: Text('Booking Requests')),
          ),
          GoRoute(
            path: '/workshop/jobs',
            builder: (_, _) => const Placeholder(child: Text('Jobs')),
          ),
          GoRoute(
            path: '/workshop/profile',
            builder: (_, _) => const Placeholder(child: Text('Profile')),
          ),
        ],
      ),
    ],
  );
}

class Placeholder extends StatelessWidget {
  final Widget child;
  const Placeholder({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: child));
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}
