import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/monogram_avatar.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/core/widgets/vehicle_image_fallback.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_list_cubit.dart';
import 'package:warsha_app/features/customer/presentation/widgets/dashboard_extra_sections.dart';
import 'package:warsha_app/features/dashboard/data/models/dashboard_model.dart';
import 'package:warsha_app/features/dashboard/presentation/bloc/customer_dashboard_cubit.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.gradientTop,
                    AppColors.gradientMid,
                    AppColors.gradientBottom,
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          SafeArea(
            bottom: false,
            child: Builder(
              builder: (context) {
                final bottomInset = MediaQuery.paddingOf(context).bottom;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, bottomInset + 96),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DashboardHeader(user: user),
                          const SizedBox(height: 28),
                          _SectionLabel(label: 'Your Fleet'),
                          const SizedBox(height: 12),
                          const _VehicleHeroSection(),
                          const SizedBox(height: 24),
                          _SectionLabel(label: 'Upcoming'),
                          const SizedBox(height: 12),
                          const _UpcomingBookingSection(),
                          const SizedBox(height: 24),
                          _SectionLabel(label: 'Quick Access'),
                          const SizedBox(height: 12),
                          const _DashboardStatsGrid(),
                          const SizedBox(height: 24),
                          _SectionLabel(label: 'Promotions & Offers'),
                          const SizedBox(height: 12),
                          const PromotionsSection(),
                          const SizedBox(height: 24),
                          _SectionLabel(label: 'Featured Workshop'),
                          const SizedBox(height: 12),
                          const FeaturedWorkshopSection(),
                          const SizedBox(height: 24),
                          _SectionLabel(label: 'Warsha News'),
                          const SizedBox(height: 12),
                          const WarshaNewsSection(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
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
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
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
            onTap: () => context.go('/customer/profile'),
            scaleTo: 0.97,
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.glowBlue, Color(0xFF1E40AF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.glowBlue.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        user?.fullName ?? 'Warsha',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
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
            return PressScale(
              onTap: () => context.push('/customer/notifications'),
              scaleTo: 0.88,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.darkCard.withValues(alpha: 0.78),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.darkBorder),
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                  if (count > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.darkBg,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          count > 9 ? '9+' : '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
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
          return const SkeletonCard(height: 292);
        }
        if (state is VehicleListError) {
          return GlassCard(
            child: Text(
              state.message,
              style: const TextStyle(color: AppColors.error),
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
                        MonogramAvatar(
                          name: vehicle.brandName!,
                          size: 28,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          name.isEmpty ? 'Your vehicle' : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (vehicle.plateNumber != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.glowBlue.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.glowBlue.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                          child: Text(
                            vehicle.plateNumber!,
                            style: const TextStyle(
                              color: AppColors.glowBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        '${vehicle.year}',
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: PressScale(
                          onTap: () =>
                              context.push('/customer/bookings/create'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.glowBlue,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Book Service',
                              style: TextStyle(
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
                            color: AppColors.darkCard,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.darkBorder),
                          ),
                          child: const Text(
                            'Details',
                            style: TextStyle(
                              color: Colors.white,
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
    _scale = Tween<double>(begin: 1, end: 1.07).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
              decoration: const BoxDecoration(
                color: AppColors.glowBlue,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.glowBlueDim,
                    blurRadius: 28,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.directions_car_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Add Your First Vehicle',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Keep service history, bookings, and reminders in one place.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.glowBlue,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, color: Colors.white, size: 16),
                SizedBox(width: 6),
                Text(
                  'Add Vehicle',
                  style: TextStyle(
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
                              vehicle.modelName ??
                                  vehicle.brandName ??
                                  'Vehicle',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (vehicle.plateNumber != null)
                              Text(
                                vehicle.plateNumber!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF9CA3AF),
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
    final candidates = bookings
        .where((b) {
          final s = b.status.toLowerCase();
          return s != 'cancelled' &&
              s != 'canceled' &&
              s != 'completed' &&
              s != 'rejected';
        })
        .toList()
      ..sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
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
                background: AppColors.glowBlue.withValues(alpha: 0.13),
                foreground: AppColors.glowBlue,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceName ?? 'Workshop service',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      workshopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: _statusLabel(booking.status)),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: AppColors.darkBorder.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                color: Color(0xFF9CA3AF),
                size: 15,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatBookingDate(booking),
                  style: const TextStyle(
                    color: Colors.white,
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
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.error,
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
                  color: AppColors.glowBlue.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.glowBlue,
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
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Cancel Booking',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Are you sure you want to cancel this booking? This action cannot be undone.',
          style: TextStyle(color: Color(0xFF9CA3AF), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Keep',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<BookingListCubit>().cancelBooking(booking.id);
            },
            child: const Text(
              'Cancel Booking',
              style: TextStyle(
                color: AppColors.error,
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
    return booking.bookingTime == null ? date : '$date at ${booking.bookingTime}';
  }
}


class _ScheduleServiceCard extends StatelessWidget {
  const _ScheduleServiceCard();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: () => context.push('/customer/bookings/create'),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.glowBlue.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.glowBlue.withValues(alpha: 0.2),
              ),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: AppColors.glowBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Schedule a Service',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Book trusted workshop care for your vehicle.',
                  style: TextStyle(
                    color: Color(0xFF9CA3AF),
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
              color: AppColors.glowBlue.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.glowBlue,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats grid ───────────────────────────────────────────────────────────────

class _DashboardStatsGrid extends StatefulWidget {
  const _DashboardStatsGrid();

  @override
  State<_DashboardStatsGrid> createState() => _DashboardStatsGridState();
}

class _DashboardStatsGridState extends State<_DashboardStatsGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return BlocBuilder<CustomerDashboardCubit, CustomerDashboardState>(
      builder: (context, state) {
        if (state is CustomerDashboardLoading ||
            state is CustomerDashboardInitial) {
          return GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.16,
            children: const [
              SkeletonCard(),
              SkeletonCard(),
              SkeletonCard(),
              SkeletonCard(),
            ],
          );
        }
        if (state is CustomerDashboardError) {
          return GlassCard(
            child: Text(
              state.message,
              style: const TextStyle(color: AppColors.error),
            ),
          );
        }

        final stats = state is CustomerDashboardLoaded
            ? state.stats
            : const CustomerDashboardModel(
                vehiclesCount: 0,
                upcomingBookings: 0,
                unreadNotifications: 0,
                serviceReminders: 0,
              );

        final cards = [
          (
            icon: Icons.directions_car_rounded,
            accentColor: const Color(0xFF2563EB),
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
            accentColor: const Color(0xFFF97316),
            value: stats.serviceReminders,
            label: 'My Jobs',
            onTap: () => context.push('/customer/jobs'),
          ),
          (
            icon: Icons.store_rounded,
            accentColor: const Color(0xFF8B5CF6),
            value: -1,
            label: 'Find Workshop',
            onTap: () => context.push('/customer/workshops'),
          ),
        ];

        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.16,
          children: List.generate(cards.length, (i) {
            final card = cards[i];
            final delay = i * 0.12;
            final interval = Interval(
              delay,
              (delay + 0.55).clamp(0.0, 1.0),
              curve: Curves.easeOut,
            );
            return AnimatedBuilder(
              animation: _entryController,
              builder: (context, child) {
                final t = interval.transform(_entryController.value);
                return Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, 18 * (1 - t)),
                    child: child,
                  ),
                );
              },
              child: _DashboardGridCard(
                icon: card.icon,
                accentColor: card.accentColor,
                numericValue: card.value,
                label: card.label,
                onTap: card.onTap,
              ),
            );
          }),
        );
      },
    );
  }
}

class _DashboardGridCard extends StatefulWidget {
  final IconData icon;
  final Color accentColor;
  final int numericValue;
  final String label;
  final VoidCallback onTap;

  const _DashboardGridCard({
    required this.icon,
    required this.accentColor,
    required this.numericValue,
    required this.label,
    required this.onTap,
  });

  @override
  State<_DashboardGridCard> createState() => _DashboardGridCardState();
}

class _DashboardGridCardState extends State<_DashboardGridCard> {
  @override
  Widget build(BuildContext context) {
    final isNav = widget.numericValue < 0;
    return PressScale(
      onTap: widget.onTap,
      scaleTo: 0.95,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: widget.accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                widget.icon,
                color: widget.accentColor,
                size: 26,
              ),
            ),
            const Spacer(),
            if (isNav)
              Icon(
                Icons.arrow_forward_rounded,
                color: widget.accentColor,
                size: 22,
              )
            else
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: widget.numericValue),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOut,
                builder: (context, value, _) => Text(
                  '$value',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Background painter ───────────────────────────────────────────────────────

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.03);
    const spacing = 24.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String _vehicleName(VehicleModel vehicle) {
  return '${vehicle.brandName ?? ''} ${vehicle.modelName ?? ''}'.trim();
}
