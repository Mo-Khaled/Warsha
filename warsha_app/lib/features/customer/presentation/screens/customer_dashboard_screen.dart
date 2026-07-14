import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/color_swatch.dart';
import 'package:warsha_app/core/utils/plate_format.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/brand_logo.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/duotone_icon_badge.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/monogram_avatar.dart';
import 'package:warsha_app/core/widgets/notification_bell.dart';
import 'package:warsha_app/core/router/route_observer.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/core/widgets/vehicle_image_fallback.dart';
import 'package:warsha_app/features/announcement/presentation/bloc/announcement_cubit.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_list_cubit.dart';
import 'package:warsha_app/features/customer/presentation/widgets/dashboard_extra_sections.dart';
import 'package:warsha_app/features/dashboard/data/models/dashboard_model.dart';
import 'package:warsha_app/features/dashboard/presentation/bloc/customer_dashboard_cubit.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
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
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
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
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    return DarkScaffold(
      showBack: false,
      body: Builder(
        builder: (context) {
          final bottomInset = MediaQuery.paddingOf(context).bottom;
          return SingleChildScrollView(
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
                      const _SectionLabel(label: 'Your Fleet'),
                      const SizedBox(height: 12),
                      const _VehicleHeroSection(),
                      const SizedBox(height: 24),
                      const _SectionLabel(label: 'Upcoming'),
                      const SizedBox(height: 12),
                      const _UpcomingBookingSection(),
                      const SizedBox(height: 24),
                      const _SectionLabel(label: 'Quick Access'),
                      const SizedBox(height: 12),
                      const _DashboardStatsRail(),
                      const SizedBox(height: 24),
                      const _SectionLabel(label: 'Promotions & Offers'),
                      const SizedBox(height: 12),
                      const PromotionsSection(),
                      SizedBox(height: 24),
                      const _SectionLabel(label: 'Featured Workshop'),
                      SizedBox(height: 12),
                      FeaturedWorkshopSection(),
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
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: context.appColors.card.withValues(alpha: 0.78),
          shape: BoxShape.circle,
          border: Border.all(color: context.appColors.border),
        ),
        child: Icon(
          Icons.settings_outlined,
          color: context.appColors.textPrimary,
          size: 21,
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
    final initials = _initials(user?.fullName ?? 'W');
    final greeting = _greeting();

    return Row(
      children: [
        Expanded(
          child: PressScale(
            onTap: () => context.push('/customer/profile'),
            scaleTo: 0.97,
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [context.appColors.glowBlue, Color(0xFF1E40AF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.glowBlue.withValues(
                          alpha: 0.35,
                        ),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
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
                        user?.fullName ?? 'Warsha',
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

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'W';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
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
          return SkeletonCard(height: 292);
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
    final name = _vehicleName(vehicle);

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
                      memCacheHeight: 340,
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
              padding: EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (vehicle.brandName != null) ...[
                        BrandLogo(
                          brandName: vehicle.brandName!,
                          brandId: vehicle.brandId,
                          size: 28,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          name.isEmpty ? 'Your vehicle' : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        '${vehicle.year}',
                        style: TextStyle(
                          color: context.appColors.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (vehicle.plateNumber != null || vehicle.colorName != null) ...[
                    SizedBox(height: 8),
                    Builder(
                      builder: (context) {
                        final swatch = resolveColorSwatch(
                          vehicle.colorId,
                          context.watch<LookupCubit>().state,
                        );
                        return Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (vehicle.plateNumber != null)
                              Container(
                                padding: EdgeInsets.symmetric(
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
                                padding: EdgeInsets.symmetric(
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
                                    if (swatch != null) ...[
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: swatch,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: context
                                                .appColors
                                                .textPrimary
                                                .withValues(alpha: 0.15),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 6),
                                    ],
                                    Text(
                                      vehicle.colorName!,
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
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: PressScale(
                          onTap: () => context.go('/customer/workshops'),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: context.appColors.glowBlue,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Find a Workshop',
                              style: TextStyle(
                                color: context.appColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      PressScale(
                        onTap: () =>
                            context.push('/customer/vehicles/${vehicle.id}'),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.card,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: context.appColors.border),
                          ),
                          child: Text(
                            'Details',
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
      duration: Duration(milliseconds: 1200),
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
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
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
                    offset: Offset(0, 12),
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
          SizedBox(height: 18),
          Text(
            'Add Your First Vehicle',
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Keep service history, bookings, and reminders in one place.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.appColors.textMuted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          SizedBox(height: 20),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: context.appColors.glowBlue,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, color: context.appColors.textPrimary, size: 16),
                SizedBox(width: 6),
                Text(
                  'Add Vehicle',
                  style: TextStyle(
                    color: context.appColors.textPrimary,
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
                            ? VehicleImageFallback(iconSize: 26)
                            : CachedNetworkImage(
                                imageUrl: vehicle.imageUrl!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                memCacheWidth: 300,
                                memCacheHeight: 200,
                                errorWidget: (_, _, _) =>
                                    VehicleImageFallback(iconSize: 26),
                              ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(9),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle.modelName ??
                                  vehicle.brandName ??
                                  'Vehicle',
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
    final workshopName = booking.workshopName ?? 'Workshop';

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
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceName ?? 'Workshop service',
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
              StatusBadge(status: _statusLabel(booking.status)),
            ],
          ),
          SizedBox(height: 14),
          Container(
            height: 1,
            color: context.appColors.border.withValues(alpha: 0.5),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                color: context.appColors.textMuted,
                size: 15,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatBookingDate(booking),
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
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: context.appColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: context.appColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: context.appColors.error,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10),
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
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Cancel Booking',
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Are you sure you want to cancel this booking? This action cannot be undone.',
          style: TextStyle(color: context.appColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Keep',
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
              'Cancel Booking',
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

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 'Confirmed';
      case 'pending':
        return 'Pending';
      case 'in_progress':
        return 'In Progress';
      default:
        return status;
    }
  }

  String _formatBookingDate(BookingModel booking) {
    final parsed = DateTime.tryParse(booking.bookingDate);
    final date = parsed == null
        ? booking.bookingDate
        : DateFormat('EEE, MMM d').format(parsed);
    return booking.bookingTime == null
        ? date
        : '$date at ${booking.bookingTime}';
  }
}

class _ScheduleServiceCard extends StatelessWidget {
  const _ScheduleServiceCard();

  @override
  Widget build(BuildContext context) {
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
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No Upcoming Bookings',
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Find a workshop to get started.',
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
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

// ── Stats grid ───────────────────────────────────────────────────────────────

/// A horizontally-scrolling rail of compact stat pills, replacing the
/// symmetric 2-column grid — breaks the "grid of square tiles" silhouette
/// that's the most recognizable generic-template signature.
class _DashboardStatsRail extends StatelessWidget {
  const _DashboardStatsRail();

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return BlocBuilder<CustomerDashboardCubit, CustomerDashboardState>(
      builder: (context, state) {
        if (state is CustomerDashboardLoading ||
            state is CustomerDashboardInitial) {
          return SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) => const SkeletonBox(width: 132, height: 88, radius: 20),
            ),
          );
        }
        if (state is CustomerDashboardError) {
          return GlassCard(
            child: Text(
              state.message,
              style: TextStyle(color: context.appColors.error),
            ),
          );
        }

        final stats = state is CustomerDashboardLoaded
            ? state.stats
            : CustomerDashboardModel(
                vehiclesCount: 0,
                upcomingBookings: 0,
                unreadNotifications: 0,
                serviceReminders: 0,
              );

        final pills = [
          (
            icon: Icons.directions_car_rounded,
            accentColor: context.appColors.glowBlue,
            value: stats.vehiclesCount,
            label: l10n.myVehicles,
            onTap: () => context.push('/customer/vehicles'),
          ),
          (
            icon: Icons.calendar_today_rounded,
            accentColor: const Color(0xFF059669),
            value: stats.upcomingBookings,
            label: l10n.upcomingBookings,
            onTap: () => context.push('/customer/bookings'),
          ),
          (
            icon: Icons.build_rounded,
            accentColor: context.appColors.secondary,
            value: stats.serviceReminders,
            label: 'My Jobs',
            onTap: () => context.push('/customer/jobs'),
          ),
          (
            icon: Icons.store_rounded,
            accentColor: context.appColors.purple,
            value: -1,
            label: 'Find Workshop',
            onTap: () => context.push('/customer/workshops'),
          ),
        ];

        return SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: pills.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final pill = pills[i];
              return EntranceFadeSlide(
                delay: Duration(milliseconds: 70 * i),
                child: _StatPill(
                  icon: pill.icon,
                  accentColor: pill.accentColor,
                  numericValue: pill.value,
                  label: pill.label,
                  onTap: pill.onTap,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final int numericValue;
  final String label;
  final VoidCallback onTap;

  const _StatPill({
    required this.icon,
    required this.accentColor,
    required this.numericValue,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isNav = numericValue < 0;
    return PressScale(
      onTap: onTap,
      profile: PressProfile.card,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: 132,
          child: Row(
            children: [
              DuotoneIconBadge(icon: icon, color: accentColor, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isNav)
                      Icon(Icons.arrow_forward_rounded, color: accentColor, size: 20)
                    else
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: numericValue),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOut,
                        builder: (context, value, _) => Text(
                          '$value',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: context.appColors.textPrimary,
                                height: 1,
                              ),
                        ),
                      ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: context.appColors.textMuted,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _vehicleName(VehicleModel vehicle) {
  return '${vehicle.brandName ?? ''} ${vehicle.modelName ?? ''}'.trim();
}
