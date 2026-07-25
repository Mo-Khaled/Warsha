import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/router/app_router.dart';
import 'package:warsha_app/core/router/customer_navigation.dart';

void main() {
  testWidgets('Profile replaces Settings on the first destination frame', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/customer/settings',
      routes: [
        GoRoute(
          path: '/customer/settings',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => replaceWithCustomerProfile(context),
              child: const Text('Open Profile'),
            ),
          ),
        ),
        GoRoute(
          path: customerProfilePath,
          pageBuilder: (context, state) => CustomerProfilePage(
            key: state.pageKey,
            child: const _AnimatedProfileProbe(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    expect(find.text('Open Profile'), findsOneWidget);

    await tester.tap(find.text('Open Profile'));
    await tester.pump();

    expect(find.text('Open Profile'), findsNothing);
    expect(find.text('Profile'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 90));
    expect(find.text('Open Profile'), findsNothing);
    expect(find.text('Profile'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Open Profile'), findsNothing);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('shared Profile action never enters Settings from Dashboard', (
    tester,
  ) async {
    final observer = _RecordingNavigatorObserver();
    final router = GoRouter(
      initialLocation: '/dashboard',
      observers: [observer],
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => Scaffold(
            body: Row(
              children: [
                TextButton(
                  key: const Key('profile-target'),
                  onPressed: () => pushCustomerProfile(context),
                  child: const Text('Profile target'),
                ),
                TextButton(
                  key: const Key('settings-target'),
                  onPressed: () => context.push('/customer/settings'),
                  child: const Text('Settings target'),
                ),
              ],
            ),
          ),
        ),
        GoRoute(
          path: customerProfilePath,
          name: 'profile',
          pageBuilder: (context, state) => CustomerProfilePage(
            key: state.pageKey,
            child: const Scaffold(body: Text('Profile surface')),
          ),
        ),
        GoRoute(
          path: '/customer/settings',
          name: 'settings',
          builder: (context, state) =>
              const Scaffold(body: Text('Settings surface')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.byKey(const Key('profile-target')));
    await tester.pump();

    expect(find.text('Profile surface'), findsOneWidget);
    expect(find.text('Settings surface'), findsNothing);
    expect(observer.pushedLocations, isNot(contains('settings')));
  });
}

class _RecordingNavigatorObserver extends NavigatorObserver {
  final List<String?> pushedLocations = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedLocations.add(route.settings.name);
    super.didPush(route, previousRoute);
  }
}

class _AnimatedProfileProbe extends StatelessWidget {
  const _AnimatedProfileProbe();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 180),
        tween: Tween(begin: 0, end: 1),
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - value)),
            child: child,
          ),
        ),
        child: const Center(child: Text('Profile')),
      ),
    );
  }
}
