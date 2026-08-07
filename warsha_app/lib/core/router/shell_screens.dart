import 'dart:ui';

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/haptics.dart';
import 'package:warsha_app/core/utils/location_permission_prompt.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/generated/app_localizations.dart';

/// Shared Android system-back handling for the bottom-nav shells: pop a
/// pushed screen if there is one, otherwise jump to the home tab, otherwise
/// let the system handle it (exits the app) — instead of the default
/// behavior of exiting immediately from any tab or any pushed screen.
void _handleShellBack(
  BuildContext context,
  bool didPop,
  int activeIndex,
  VoidCallback goHome,
) {
  if (didPop) return;
  final router = GoRouter.of(context);
  if (router.canPop()) {
    router.pop();
  } else if (activeIndex != 0) {
    goHome();
  } else {
    SystemNavigator.pop();
  }
}

// The five root tab paths — nav bar is ONLY visible on these exact routes.
const _customerMainRoutes = {
  '/customer/home',
  '/customer/vehicles',
  '/customer/ai',
  '/customer/workshops',
  '/customer/bookings',
};

class CustomerShellScreen extends StatefulWidget {
  final String location;
  final Widget child;
  const CustomerShellScreen({
    super.key,
    required this.location,
    required this.child,
  });

  @override
  State<CustomerShellScreen> createState() => _CustomerShellScreenState();
}

class _CustomerShellScreenState extends State<CustomerShellScreen> {
  @override
  void initState() {
    super.initState();
    // Primes location permission once per install, as early as the
    // customer shell mounts — see maybePromptLocationPermissionOnStartup.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) maybePromptLocationPermissionOnStartup(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final normalizedLocation = _normalizeLocation(widget.location);
    final showNav = _customerMainRoutes.contains(normalizedLocation);
    final activeIndex = _tabIndex(normalizedLocation);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) => _handleShellBack(
        context,
        didPop,
        activeIndex,
        () => _onTap(context, 0),
      ),
      child: Scaffold(
        extendBody: showNav,
        body: widget.child,
        bottomNavigationBar: showNav
            ? _FloatingGlassBar(
                navBar: AnimatedBottomNavigationBar.builder(
                  itemCount: 4,
                  tabBuilder: (index, isActive) => _NavTab(
                    icon: switch (index) {
                      0 => Icons.home_rounded,
                      1 => Icons.directions_car_rounded,
                      2 => Icons.store_rounded,
                      _ => Icons.calendar_month_rounded,
                    },
                    label: switch (index) {
                      0 => l10n.home,
                      1 => l10n.vehicles,
                      2 => l10n.workshops,
                      _ => l10n.bookings,
                    },
                    isActive: isActive,
                  ),
                  activeIndex: activeIndex,
                  onTap: (index) => _onTap(context, index),
                  gapLocation: GapLocation.center,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  height: _FloatingGlassBar.barHeight,
                  safeAreaValues: const SafeAreaValues(bottom: false),
                  leftCornerRadius: 0,
                  rightCornerRadius: 0,
                ),
                centerFab: _AiFab(
                  isActive: normalizedLocation == '/customer/ai',
                  label: l10n.aiAssistant,
                  onTap: () => context.go('/customer/ai'),
                ),
              )
            : null,
      ),
    );
  }

  int _tabIndex(String location) {
    if (location == '/customer/vehicles') return 1;
    if (location == '/customer/workshops') return 2;
    if (location == '/customer/bookings') return 3;
    if (location == '/customer/ai')
      return -1; // AI opens via the floating button, not a tab.
    return 0;
  }

  String _normalizeLocation(String value) {
    if (value.length > 1 && value.endsWith('/')) {
      return value.substring(0, value.length - 1);
    }
    return value;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/customer/home');
      case 1:
        context.go('/customer/vehicles');
      case 2:
        context.go('/customer/workshops');
      case 3:
        context.go('/customer/bookings');
    }
  }
}

/// Wraps a nav bar (with a transparent background) in an inset, fully
/// rounded "liquid glass" pill: a strong frosted blur, a soft diagonal tint,
/// a thin light-catching rim, and a top sheen highlight layered on top —
/// non-interactive, so it never steals taps from the bar underneath.
class _FloatingGlassBar extends StatelessWidget {
  final Widget navBar;
  final Widget? centerFab;

  const _FloatingGlassBar({required this.navBar, this.centerFab});

  static const _radius = 32.0;
  static const barHeight = 64.0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        0,
        12,
        bottomInset > 0 ? bottomInset : 16,
      ),
      child: SizedBox(
        height: barHeight,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // A single clip around the glass background AND the nav bar
            // together — two independent ClipRRects at the same radius left
            // a visible seam at the shared edge, since the nav bar package
            // never actually rounds its own bottom corners internally and
            // correctness depended entirely on the outer clip lining up
            // pixel-for-pixel with a second, separate one.
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_radius),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                context.appColors.card.withValues(alpha: 0.5),
                                context.appColors.card.withValues(alpha: 0.72),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Liquid sheen: a soft highlight sweeping the top half,
                    // like light glancing off curved glass.
                    IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.55],
                            colors: [
                              Colors.white.withValues(alpha: 0.16),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(child: navBar),
                    // Hairline rim: a crisp, token-driven edge that reads as a
                    // professional border in both light and dark themes, plus
                    // a subtle top highlight so the glass catches light.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(_radius),
                            border: Border.all(
                              color: context.appColors.border.withValues(
                                alpha: 0.6,
                              ),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (centerFab != null) Positioned(top: -14, child: centerFab!),
          ],
        ),
      ),
    );
  }
}

/// Icon + (label shown only while active) tab content, matching the app's
/// existing nav-icon styling across both customer and workshop shells.
class _NavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;

  const _NavTab({
    required this.icon,
    required this.label,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? context.appColors.glowBlue
        : context.appColors.textTertiary;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// The floating "AI Assistant" center button, rendered above the glass bar's
/// top edge. Keeps the slow idle "breathing" pulse from the previous bespoke
/// nav bar as a small polish touch.
class _AiFab extends StatefulWidget {
  final bool isActive;
  final String label;
  final VoidCallback onTap;

  const _AiFab({
    required this.isActive,
    required this.label,
    required this.onTap,
  });

  @override
  State<_AiFab> createState() => _AiFabState();
}

class _AiFabState extends State<_AiFab> with SingleTickerProviderStateMixin {
  late final AnimationController _breatheController;

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breatheController.dispose();
    super.dispose();
  }

  void _handleTap() {
    Haptics.light();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      button: true,
      selected: widget.isActive,
      child: Tooltip(
        message: widget.label,
        child: AnimatedBuilder(
          animation: _breatheController,
          builder: (context, child) {
            final breathe = 1.0 + _breatheController.value * 0.05;
            return Transform.scale(scale: breathe, child: child);
          },
          child: PressScale(
            onTap: _handleTap,
            scaleTo: 0.9,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.appColors.glowBlue,
                    context.appColors.glowBlue.withValues(alpha: 0.75),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: context.appColors.glowBlue.withValues(alpha: 0.55),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
                border: Border.all(
                  color: widget.isActive
                      ? context.appColors.textPrimary.withValues(alpha: 0.24)
                      : Colors.white.withValues(alpha: 0.3),
                  width: widget.isActive ? 1 : 1.5,
                ),
              ),
              child: Icon(
                Icons.smart_toy_rounded,
                color: context.appColors.textPrimary,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WorkshopShellScreen extends StatelessWidget {
  final Widget child;
  const WorkshopShellScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final currentIndex = _currentIndex(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) => _handleShellBack(
        context,
        didPop,
        currentIndex,
        () => _onTap(context, 0),
      ),
      child: Scaffold(
        extendBody: true,
        body: child,
        bottomNavigationBar: _FloatingGlassBar(
          navBar: AnimatedBottomNavigationBar.builder(
            itemCount: 4,
            tabBuilder: (index, isActive) => _NavTab(
              icon: switch (index) {
                0 => Icons.home_rounded,
                1 => Icons.calendar_today_rounded,
                2 => Icons.build_rounded,
                _ => Icons.settings_rounded,
              },
              label: switch (index) {
                0 => l10n.home,
                1 => l10n.bookingRequests,
                2 => l10n.jobs,
                _ => l10n.settings,
              },
              isActive: isActive,
            ),
            activeIndex: currentIndex,
            onTap: (index) => _onTap(context, index),
            gapLocation: GapLocation.none,
            backgroundColor: Colors.transparent,
            elevation: 0,
            height: _FloatingGlassBar.barHeight,
            safeAreaValues: const SafeAreaValues(bottom: false),
            leftCornerRadius: 0,
            rightCornerRadius: 0,
          ),
        ),
      ),
    );
  }

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/workshop/requests')) return 1;
    if (location.startsWith('/workshop/jobs')) return 2;
    if (location.startsWith('/workshop/settings')) return 3;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/workshop/home');
      case 1:
        context.go('/workshop/requests');
      case 2:
        context.go('/workshop/jobs');
      case 3:
        context.go('/workshop/settings');
    }
  }
}

class AdminShellScreen extends StatelessWidget {
  final Widget child;
  const AdminShellScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) => _handleShellBack(
        context,
        didPop,
        currentIndex,
        () => _onTap(context, 0),
      ),
      child: Scaffold(
        body: child,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (i) => _onTap(context, i),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Users',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.store_outlined),
              activeIcon: Icon(Icons.store),
              label: 'Workshops',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.tune_outlined),
              activeIcon: Icon(Icons.tune),
              label: 'Lookups',
            ),
          ],
        ),
      ),
    );
  }

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/admin/users')) return 1;
    if (location.startsWith('/admin/workshops')) return 2;
    if (location.startsWith('/admin/lookups')) return 3;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/admin/home');
      case 1:
        context.go('/admin/users');
      case 2:
        context.go('/admin/workshops');
      case 3:
        context.go('/admin/lookups');
    }
  }
}
