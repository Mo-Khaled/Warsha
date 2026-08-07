import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/localization/arabic_digits.dart';
import 'package:warsha_app/core/localization/display_name.dart';
import 'package:warsha_app/core/router/customer_navigation.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/color_swatch.dart';
import 'package:warsha_app/core/utils/plate_format.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/brand_logo.dart';
import 'package:warsha_app/core/widgets/brand_logo_preloader.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/monogram_avatar.dart';
import 'package:warsha_app/core/widgets/notification_bell.dart';
import 'package:warsha_app/core/router/route_observer.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/core/widgets/user_avatar.dart';
import 'package:warsha_app/core/widgets/vehicle_image_fallback.dart';
import 'package:warsha_app/features/announcement/presentation/bloc/announcement_cubit.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_list_cubit.dart';
import 'package:warsha_app/features/customer/presentation/widgets/dashboard_extra_sections.dart';
import 'package:warsha_app/features/dashboard/presentation/bloc/customer_dashboard_cubit.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with RouteAware {
  late final StreamSubscription<RefreshDomain> _refreshSubscription;

  @override
  void initState() {
    super.initState();
    _refreshSubscription = sl<DomainRefreshNotifier>().changes.listen(
      _handleRefresh,
    );
  }

  void _handleRefresh(RefreshDomain domain) {
    if (!mounted) return;
    switch (domain) {
      case RefreshDomain.vehicles:
        context.read<CustomerDashboardCubit>().loadDashboard();
        context.read<VehicleListCubit>().loadVehicles();
        return;
      case RefreshDomain.bookings:
        context.read<CustomerDashboardCubit>().loadDashboard();
        context.read<BookingListCubit>().loadMyBookings();
        return;
      case RefreshDomain.notifications:
        // The bell badge here reads CustomerDashboardCubit's own
        // unreadNotifications stat, not NotificationCubit directly.
        context.read<CustomerDashboardCubit>().loadDashboard();
        return;
      case RefreshDomain.profile:
      case RefreshDomain.support:
      case RefreshDomain.workshop:
        return;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    _refreshSubscription.cancel();
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // A pushed screen (e.g. notifications) was popped back to this
    // dashboard — reload so the unread-notifications badge reflects any
    // notifications read while the user was away from this screen.
    context.read<CustomerDashboardCubit>().loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    return DarkScaffold(
      showBack: false,
      body: Builder(
        builder: (context) {
          final bottomInset = MediaQuery.paddingOf(context).bottom;
          return TirePullToRefresh(
            onRefresh: () async {
              await context.read<CustomerDashboardCubit>().loadDashboard();
              if (!context.mounted) return;
              await context.read<VehicleListCubit>().loadVehicles();
              if (!context.mounted) return;
              await context.read<BookingListCubit>().loadMyBookings();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20, 18, 20, bottomInset + 96),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 840),
                  child: BlocProvider(
                    create: (_) => sl<AnnouncementCubit>()..loadAll(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DashboardHeader(user: user),
                        const SizedBox(height: 20),
                        const WarshaNewsSection(),
                        const SizedBox(height: 24),
                        _SectionLabel(label: l10n.yourFleetLabel),
                        const SizedBox(height: 12),
                        const _VehicleHeroSection(),
                        const SizedBox(height: 24),
                        _SectionLabel(label: l10n.upcomingLabel),
                        const SizedBox(height: 12),
                        const _UpcomingBookingSection(),
                        const SizedBox(height: 24),
                        _SectionLabel(label: l10n.dashboardPromotionsLabel),
                        const SizedBox(height: 12),
                        const PromotionsSection(),
                        const SizedBox(height: 24),
                        _SectionLabel(label: l10n.featuredWorkshopLabel),
                        const SizedBox(height: 12),
                        const FeaturedWorkshopSection(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Section label ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: context.appColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  final VoidCallback onTap;
  const _SettingsButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.88,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Icon(
            Icons.settings_outlined,
            color: context.appColors.textPrimary,
            size: 22,
          ),
        ),
      ),
    );
  }
}

// ── Header ───────────────────────────────────────────────────────────────────

class _DashboardHeader extends StatelessWidget {
  final AuthUser? user;

  const _DashboardHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final currentUser = user;
    final name = currentUser == null
        ? null
        : displayName(context, currentUser.fullName, currentUser.nameAr);
    final greeting = _greeting(l10n);

    return Row(
      children: [
        Expanded(
          child: PressScale(
            onTap: () => pushCustomerProfile(context),
            scaleTo: 0.97,
            child: Row(
              children: [
                UserAvatar(photoUrl: currentUser?.photoUrl, name: name ?? 'W'),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: TextStyle(
                          color: context.appColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        name ?? l10n.guestUserFallback,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.appColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        BlocBuilder<CustomerDashboardCubit, CustomerDashboardState>(
          builder: (context, state) {
            final count = state is CustomerDashboardLoaded
                ? state.stats.unreadNotifications
                : 0;
            return NotificationBell(
              unreadCount: count,
              onTap: () => context.push('/customer/notifications'),
            );
          },
        ),
        const SizedBox(width: 8),
        _SettingsButton(onTap: () => context.push('/customer/settings')),
      ],
    );
  }

  String _greeting(S l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 17) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }
}

// ── Vehicle section ──────────────────────────────────────────────────────────

class _VehicleHeroSection extends StatelessWidget {
  const _VehicleHeroSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VehicleListCubit, VehicleListState>(
      builder: (context, state) {
        if (state is VehicleListLoading || state is VehicleListInitial) {
          return const SkeletonCard(height: 292);
        }
        if (state is VehicleListError) {
          return GlassCard(
            child: Text(
              state.message,
              style: TextStyle(color: context.appColors.error),
            ),
          );
        }
        if (state is VehicleListLoaded) {
          if (state.vehicles.isEmpty) return const _AddFirstVehicleCard();
          final vehicle = state.vehicles.first;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrandLogoPreloader(
                brandIds: state.vehicles.map((vehicle) => vehicle.brandId),
              ),
              _HeroVehicleCard(vehicle: vehicle),
              if (state.vehicles.length > 1) ...[
                const SizedBox(height: 14),
                _VehicleGallery(vehicles: state.vehicles.skip(1).toList()),
              ],
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _HeroVehicleCard extends StatelessWidget {
  final VehicleModel vehicle;

  const _HeroVehicleCard({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final name = vehicleDisplayName(context, vehicle);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.circular(24),
        onTap: () => context.push('/customer/vehicles/${vehicle.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 170,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (vehicle.imageUrl != null)
                    CachedNetworkImage(
                      imageUrl: vehicle.imageUrl!,
                      fit: BoxFit.cover,
                      memCacheWidth: 800,
                      placeholder: (_, _) => const SkeletonBox(
                        height: 170,
                        width: double.infinity,
                        radius: 0,
                      ),
                      errorWidget: (_, _, _) => const VehicleImageFallback(),
                    )
                  else
                    const VehicleImageFallback(),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xCC0B1220)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (vehicle.brandName != null) ...[
                        BrandLogo(
                          brandName: displayName(
                            context,
                            vehicle.brandName!,
                            vehicle.brandNameAr,
                          ),
                          brandId: vehicle.brandId,
                          size: 28,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          name.isEmpty ? l10n.yourVehicleFallback : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        localizeYear(context, vehicle.year),
                        style: TextStyle(
                          color: context.appColors.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (vehicle.plateNumber != null ||
                      vehicle.colorName != null) ...[
                    const SizedBox(height: 8),
                    Builder(
                      builder: (context) {
                        final swatch = parseHexColor(vehicle.colorHexValue);
                        return Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (vehicle.plateNumber != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: context.appColors.glowBlue.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: context.appColors.glowBlue
                                        .withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  formatPlateNumber(vehicle.plateNumber),
                                  style: TextStyle(
                                    color: context.appColors.glowBlue,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            if (vehicle.colorName != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: context.appColors.glowBlue.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: context.appColors.glowBlue
                                        .withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        // Falls back to a neutral gray dot
                                        // when the color lookup has no hex
                                        // value set yet, so the tag still
                                        // reads as "this is a color" instead
                                        // of silently dropping the swatch.
                                        color:
                                            swatch ??
                                            context.appColors.textTertiary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: context.appColors.textPrimary
                                              .withValues(alpha: 0.15),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      localizeColor(
                                        context,
                                        vehicle.colorName,
                                        vehicle.colorNameAr,
                                      ),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: context.appColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: PressScale(
                          onTap: () => context.go('/customer/workshops'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: context.appColors.glowBlue,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              l10n.findAWorkshop,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      PressScale(
                        onTap: () =>
                            context.push('/customer/vehicles/${vehicle.id}'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.card,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: context.appColors.border),
                          ),
                          child: Text(
                            l10n.detailsLabel,
                            style: TextStyle(
                              color: context.appColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddFirstVehicleCard extends StatefulWidget {
  const _AddFirstVehicleCard();

  @override
  State<_AddFirstVehicleCard> createState() => _AddFirstVehicleCardState();
}

class _AddFirstVehicleCardState extends State<_AddFirstVehicleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _scale = Tween<double>(
      begin: 1,
      end: 1.07,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: () => context.push('/customer/vehicles/add'),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        children: [
          ScaleTransition(
            scale: _scale,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: context.appColors.glowBlue,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: context.appColors.glowBlueDim,
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Icon(
                Icons.directions_car_rounded,
                color: context.appColors.textPrimary,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            S.of(context)!.addFirstVehicleTitle,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            S.of(context)!.addFirstVehicleSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.appColors.textMuted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: context.appColors.glowBlue,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  S.of(context)!.addVehicle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleGallery extends StatelessWidget {
  final List<VehicleModel> vehicles;

  const _VehicleGallery({required this.vehicles});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 122,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: vehicles.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final vehicle = vehicles[index];
          return GestureDetector(
            onTap: () => context.push('/customer/vehicles/${vehicle.id}'),
            child: SizedBox(
              width: 104,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: GlassCard(
                  padding: EdgeInsets.zero,
                  borderRadius: BorderRadius.circular(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: vehicle.imageUrl == null
                            ? const VehicleImageFallback(iconSize: 26)
                            : CachedNetworkImage(
                                imageUrl: vehicle.imageUrl!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                memCacheWidth: 300,
                                errorWidget: (_, _, _) =>
                                    const VehicleImageFallback(iconSize: 26),
                              ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(9),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle.modelName != null
                                  ? displayName(
                                      context,
                                      vehicle.modelName!,
                                      vehicle.modelNameAr,
                                    )
                                  : vehicle.brandName != null
                                  ? displayName(
                                      context,
                                      vehicle.brandName!,
                                      vehicle.brandNameAr,
                                    )
                                  : S.of(context)!.vehicle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: context.appColors.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (vehicle.plateNumber != null)
                              Text(
                                formatPlateNumber(vehicle.plateNumber),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.appColors.textMuted,
                                  fontSize: 10,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Booking section ──────────────────────────────────────────────────────────

class _UpcomingBookingSection extends StatelessWidget {
  const _UpcomingBookingSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingListCubit, BookingListState>(
      builder: (context, state) {
        if (state is BookingListLoading || state is BookingListInitial) {
          return const SkeletonCard(height: 138);
        }
        if (state is BookingListLoaded) {
          final booking = _upcomingBooking(state.bookings);
          if (booking == null) return const _ScheduleServiceCard();
          return _UpcomingBookingCard(booking: booking);
        }
        return const _ScheduleServiceCard();
      },
    );
  }

  BookingModel? _upcomingBooking(List<BookingModel> bookings) {
    final candidates = bookings.where((b) {
      final s = b.status.toLowerCase();
      return s != 'cancelled' &&
          s != 'canceled' &&
          s != 'completed' &&
          s != 'rejected';
    }).toList()..sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
    return candidates.isEmpty ? null : candidates.first;
  }
}

class _UpcomingBookingCard extends StatelessWidget {
  final BookingModel booking;

  const _UpcomingBookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final workshopName = booking.workshopName ?? l10n.workshopFallbackTitle;

    return GlassCard(
      onTap: () => context.push('/customer/bookings/${booking.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MonogramAvatar(
                name: workshopName,
                background: context.appColors.glowBlue.withValues(alpha: 0.13),
                foreground: context.appColors.glowBlue,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceName == null
                          ? l10n.workshopServiceFallback
                          : localizeServiceName(context, booking.serviceName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      workshopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: _statusLabel(l10n, booking.status)),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: context.appColors.border.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                color: context.appColors.textMuted,
                size: 15,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatBookingDate(l10n, booking),
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _confirmCancel(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.appColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: context.appColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    l10n.cancel,
                    style: TextStyle(
                      color: context.appColors.error,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.appColors.glowBlue.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: context.appColors.glowBlue,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    final l10n = S.of(context)!;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.cancelBookingTitle,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.cancelBookingWarning,
          style: TextStyle(color: context.appColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n.keepLabel,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<BookingListCubit>().cancelBooking(booking.id);
              if (context.mounted) {
                context.read<CustomerDashboardCubit>().loadDashboard();
              }
            },
            child: Text(
              l10n.cancelBookingTitle,
              style: TextStyle(
                color: context.appColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(S l10n, String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return l10n.confirmed;
      case 'pending':
        return l10n.pending;
      case 'in_progress':
        return l10n.inProgress;
      default:
        return status;
    }
  }

  String _formatBookingDate(S l10n, BookingModel booking) {
    final parsed = DateTime.tryParse(booking.bookingDate);
    final date = parsed == null
        ? booking.bookingDate
        : DateFormat('EEE, MMM d').format(parsed);
    return booking.bookingTime == null
        ? date
        : l10n.dateAtTime(date, booking.bookingTime!);
  }
}

class _ScheduleServiceCard extends StatelessWidget {
  const _ScheduleServiceCard();

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return GlassCard(
      onTap: () => context.go('/customer/workshops'),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.appColors.glowBlue.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: context.appColors.glowBlue.withValues(alpha: 0.2),
              ),
            ),
            child: Icon(
              Icons.store_rounded,
              color: context.appColors.glowBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.noUpcomingBookingsTitle,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.findWorkshopToGetStarted,
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: context.appColors.glowBlue.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_forward_rounded,
              color: context.appColors.glowBlue,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}
