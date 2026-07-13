import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/haptics.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/generated/app_localizations.dart';

// The five root tab paths ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â nav bar is ONLY visible on these exact routes.
const _customerMainRoutes = {
  '/customer/home',
  '/customer/vehicles',
  '/customer/ai',
  '/customer/workshops',
  '/customer/profile',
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
  // 0 = top of page (nav bar fully expanded), 1 = scrolled down (shrunk).
  double _scrollShrink = 0;

  bool _onScrollNotification(ScrollNotification notification) {
    final shrink = (notification.metrics.pixels / 80).clamp(0.0, 1.0);
    if (shrink != _scrollShrink) setState(() => _scrollShrink = shrink);
    return false; // let the notification keep bubbling.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final normalizedLocation = _normalizeLocation(widget.location);
    final showNav = _customerMainRoutes.contains(normalizedLocation);

    return Scaffold(
      extendBody: showNav,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: widget.child,
      ),
      bottomNavigationBar: showNav
          ? _PremiumNavBar(
              currentIndex: _currentIndex(normalizedLocation),
              scrollShrink: _scrollShrink,
              onTap: (index) => _onTap(context, index),
              items: [
                _PremiumNavItem(icon: Icons.home_rounded, label: l10n.home),
                const _PremiumNavItem(
                  icon: Icons.directions_car_rounded,
                  label: 'Vehicles',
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
  final double scrollShrink;
  final ValueChanged<int> onTap;
  final List<_PremiumNavItem> items;

  const _PremiumNavBar({
    required this.currentIndex,
    required this.scrollShrink,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final height = lerpDouble(72, 60, scrollShrink)!;
    final horizontalMargin = lerpDouble(16, 24, scrollShrink)!;
    final cardOpacity = lerpDouble(0.85, 0.55, scrollShrink)!;
    final blurSigma = lerpDouble(20, 8, scrollShrink)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalMargin,
        0,
        horizontalMargin,
        bottomInset + 8,
      ),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 220),
        curve: Curves.easeOut,
        height: height,
        // Stack (not ClipRRect around everything) so the glass background can
        // be clipped to the rounded rect while the Row on top ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â including the
        // AI button that floats above the bar via Transform.translate ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â stays
        // unclipped and doesn't get its top sliced off.
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: blurSigma,
                    sigmaY: blurSigma,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.appColors.card.withValues(alpha: cardOpacity),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: context.appColors.border.withValues(alpha: 0.72),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: context.appColors.glowBlueDim,
                          blurRadius: 28,
                          spreadRadius: -2,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Side tabs are clipped to the bar's rounded rect so their
            // active-state scale/glow can never poke outside it.
            // `Positioned.fill` forces tight constraints down through the
            // ClipRRect to the Row, so the clip matches the full bar height
            // (not just the Row's shrink-wrapped content height) while
            // normal content stays centered and unclipped inside it.
            // The center AI button is deliberately excluded from this clip
            // (rendered separately below) since it's meant to float above
            // the bar.
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(items.length, (index) {
                    if (items[index].isCenter) {
                      return const Expanded(child: SizedBox());
                    }
                    return _PremiumNavButton(
                      item: items[index],
                      isActive: currentIndex == index,
                      onTap: () => onTap(index),
                    );
                  }),
                ),
              ),
            ),
            // Floating center button ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â only present when a center item exists.
            if (items.any((i) => i.isCenter))
              _PremiumNavButton(
                item: items.firstWhere((i) => i.isCenter),
                isActive:
                    currentIndex == items.indexWhere((i) => i.isCenter),
                onTap: () => onTap(items.indexWhere((i) => i.isCenter)),
              ),
          ],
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

class _PremiumNavButton extends StatefulWidget {
  final _PremiumNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  const _PremiumNavButton({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_PremiumNavButton> createState() => _PremiumNavButtonState();
}

class _PremiumNavButtonState extends State<_PremiumNavButton>
    with TickerProviderStateMixin {
  // Slow idle "breathing" pulse for the center AI button.
  late final AnimationController _breatheController;

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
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
    if (widget.item.isCenter) {
      // Rendered directly in the Stack (not inside the clipped Row) so it
      // can float above the navbar without being clipped ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â no `Expanded`
      // here since that requires a Flex ancestor, not a Stack.
      return Semantics(
        label: widget.item.label,
        button: true,
        selected: widget.isActive,
        child: Tooltip(
          message: widget.item.label,
          child: Transform.translate(
            offset: Offset(0, -14),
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
                    color: context.appColors.glowBlue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.glowBlue.withValues(alpha: 0.55),
                        blurRadius: 28,
                        offset: Offset(0, 10),
                      ),
                    ],
                    border: Border.all(
                      color: widget.isActive
                          ? context.appColors.textPrimary.withValues(alpha: 0.24)
                          : Colors.transparent,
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
        ),
      );
    }

    final iconColor = widget.isActive
        ? context.appColors.glowBlue
        : context.appColors.textTertiary;

    return Expanded(
      child: Semantics(
        label: widget.item.label,
        button: true,
        selected: widget.isActive,
        child: Tooltip(
          message: widget.item.label,
          child: PressScale(
          onTap: _handleTap,
          scaleTo: 0.94,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: widget.isActive ? 1.0 : 0.0),
            duration: Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            builder: (context, t, _) {
              // `t` intentionally overshoots past 1.0 mid-bounce (that's what
              // Curves.easeOutBack does) ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â fine for the transform below, but
              // Opacity/withValues(alpha:) assert their input stays in
              // [0, 1], so anything derived from `t` for color/opacity must
              // use the clamped value instead.
              final visualT = t.clamp(0.0, 1.0);
              final scale = 1.0 + 0.04 * t;
              return Transform.scale(
                scale: scale,
                child: SizedBox(
                  height: 58,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 42,
                        height: 42,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: context.appColors.glowBlue.withValues(
                                  alpha: 0.14 * visualT,
                                ),
                                border: Border.all(
                                  color: context.appColors.glowBlue.withValues(
                                    alpha: 0.22 * visualT,
                                  ),
                                ),
                                boxShadow: visualT > 0.02
                                    ? [
                                        BoxShadow(
                                          color: context.appColors.glowBlue.withValues(
                                            alpha: 0.42 * visualT,
                                          ),
                                          blurRadius: 18 * visualT,
                                          spreadRadius: 2 * visualT,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: SizedBox.expand(),
                            ),
                            Icon(widget.item.icon, color: iconColor, size: 24),
                          ],
                        ),
                      ),
                      if (visualT > 0.5)
                        Opacity(
                          opacity: (visualT - 0.5) * 2,
                          child: Text(
                            widget.item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.appColors.glowBlue,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
  }
}

class WorkshopShellScreen extends StatefulWidget {
  final Widget child;
  const WorkshopShellScreen({super.key, required this.child});

  @override
  State<WorkshopShellScreen> createState() => _WorkshopShellScreenState();
}

class _WorkshopShellScreenState extends State<WorkshopShellScreen> {
  double _scrollShrink = 0;

  bool _onScrollNotification(ScrollNotification notification) {
    final shrink = (notification.metrics.pixels / 80).clamp(0.0, 1.0);
    if (shrink != _scrollShrink) setState(() => _scrollShrink = shrink);
    return false;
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

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final currentIndex = _currentIndex(context);

    return Scaffold(
      extendBody: true,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: widget.child,
      ),
      bottomNavigationBar: _PremiumNavBar(
        currentIndex: currentIndex,
        scrollShrink: _scrollShrink,
        onTap: (i) => _onTap(context, i),
        items: [
          _PremiumNavItem(icon: Icons.home_rounded, label: l10n.home),
          _PremiumNavItem(
            icon: Icons.calendar_today_rounded,
            label: l10n.bookingRequests,
          ),
          _PremiumNavItem(icon: Icons.build_rounded, label: l10n.jobs),
          _PremiumNavItem(icon: Icons.person_rounded, label: l10n.profile),
        ],
      ),
    );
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
