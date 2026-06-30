import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/generated/app_localizations.dart';

// The five root tab paths — nav bar is ONLY visible on these exact routes.
const _customerMainRoutes = {
  '/customer/home',
  '/customer/vehicles',
  '/customer/ai',
  '/customer/workshops',
  '/customer/profile',
};

class CustomerShellScreen extends StatelessWidget {
  final String location;
  final Widget child;
  const CustomerShellScreen({
    super.key,
    required this.location,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final normalizedLocation = _normalizeLocation(location);
    final showNav = _customerMainRoutes.contains(normalizedLocation);

    return Scaffold(
      extendBody: showNav,
      body: child,
      bottomNavigationBar: showNav
          ? _PremiumNavBar(
              currentIndex: _currentIndex(normalizedLocation),
              onTap: (index) => _onTap(context, index),
              items: [
                _PremiumNavItem(icon: Icons.home_rounded, label: l10n.home),
                _PremiumNavItem(
                  icon: Icons.directions_car_rounded,
                  label: l10n.myVehicles,
                ),
                _PremiumNavItem(
                  icon: Icons.smart_toy_rounded,
                  label: l10n.aiAssistant,
                  isCenter: true,
                ),
                const _PremiumNavItem(
                  icon: Icons.store_rounded,
                  label: 'Workshops',
                ),
                _PremiumNavItem(
                  icon: Icons.person_rounded,
                  label: l10n.profile,
                ),
              ],
            )
          : null,
    );
  }

  int _currentIndex(String location) {
    if (location == '/customer/vehicles') return 1;
    if (location == '/customer/ai') return 2;
    if (location == '/customer/workshops') return 3;
    if (location == '/customer/profile') return 4;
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
        context.go('/customer/ai');
      case 3:
        context.go('/customer/workshops');
      case 4:
        context.go('/customer/profile');
    }
  }
}

class _PremiumNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<_PremiumNavItem> items;

  const _PremiumNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 16),
      child: SizedBox(
        height: 72,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.darkBorder),
            boxShadow: const [
              BoxShadow(
                color: AppColors.glowBlueDim,
                blurRadius: 28,
                spreadRadius: -2,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              return _PremiumNavButton(
                item: items[index],
                isActive: currentIndex == index,
                onTap: () => onTap(index),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _PremiumNavItem {
  final IconData icon;
  final String label;
  final bool isCenter;

  const _PremiumNavItem({
    required this.icon,
    required this.label,
    this.isCenter = false,
  });
}

class _PremiumNavButton extends StatelessWidget {
  final _PremiumNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  const _PremiumNavButton({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = isActive ? AppColors.glowBlue : const Color(0xFF6B7280);

    if (item.isCenter) {
      return Expanded(
        child: Tooltip(
          message: item.label,
          child: Transform.translate(
            offset: const Offset(0, -12),
            child: GestureDetector(
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.glowBlue,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.glowBlueDim,
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                  border: Border.all(
                    color: isActive ? Colors.white24 : Colors.transparent,
                  ),
                ),
                child: const Icon(
                  Icons.smart_toy_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: Tooltip(
        message: item.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              width: 52,
              height: 40,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.glowBlue.withValues(alpha: 0.10)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: isActive ? -2 : 0),
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                builder: (context, dy, child) {
                  return Transform.translate(
                    offset: Offset(0, dy),
                    child: child,
                  );
                },
                child: Icon(item.icon, color: iconColor, size: 24),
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
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex(context),
        onTap: (i) => _onTap(context, i),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_today_outlined),
            activeIcon: const Icon(Icons.calendar_today),
            label: l10n.bookingRequests,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.build_outlined),
            activeIcon: const Icon(Icons.build),
            label: l10n.jobs,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/workshop/requests')) return 1;
    if (location.startsWith('/workshop/jobs')) return 2;
    if (location.startsWith('/workshop/profile')) return 3;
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
        context.go('/workshop/profile');
    }
  }
}

class AdminShellScreen extends StatelessWidget {
  final Widget child;
  const AdminShellScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex(context),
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
