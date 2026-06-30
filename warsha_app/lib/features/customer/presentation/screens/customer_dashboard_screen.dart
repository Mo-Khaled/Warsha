import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/widgets/vehicle_image_fallback.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/presentation/bloc/booking_list_cubit.dart';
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
                  padding: EdgeInsets.fromLTRB(20, 18, 20, bottomInset + 88),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DashboardHeader(user: user),
                          const SizedBox(height: 24),
                          const _VehicleHeroSection(),
                          const SizedBox(height: 18),
                          const _UpcomingBookingSection(),
                          const SizedBox(height: 18),
                          const _DashboardStatsGrid(),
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

class _DashboardHeader extends StatelessWidget {
  final AuthUser? user;

  const _DashboardHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final initials = _initials(user?.fullName ?? 'W');

    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.darkCard,
          child: Text(
            initials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome back,',
                style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
              ),
              Text(
                user?.fullName ?? 'Warsha',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        BlocBuilder<CustomerDashboardCubit, CustomerDashboardState>(
          builder: (context, state) {
            final count = state is CustomerDashboardLoaded
                ? state.stats.unreadNotifications
                : 0;
            return GestureDetector(
              onTap: () => context.push('/customer/notifications'),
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
                          border: Border.all(color: AppColors.darkBg),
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

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'W';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}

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

    return GlassCard(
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
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Your vehicle' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        vehicle.plateNumber != null
                            ? '${vehicle.plateNumber} | ${vehicle.year}'
                            : '${vehicle.year}',
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.push('/customer/vehicles/${vehicle.id}'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: AppColors.glowBlue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: const Text('View Details'),
                ),
              ],
            ),
          ),
        ],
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
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scale = Tween<double>(
      begin: 1,
      end: 1.08,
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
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
                    blurRadius: 26,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 30),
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
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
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
                            vehicle.modelName ?? vehicle.brandName ?? 'Vehicle',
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
          );
        },
      ),
    );
  }
}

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
    final candidates = bookings.where((booking) {
      final status = booking.status.toLowerCase();
      return status != 'cancelled' &&
          status != 'canceled' &&
          status != 'completed' &&
          status != 'rejected';
    }).toList()..sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
    return candidates.isEmpty ? null : candidates.first;
  }
}

class _UpcomingBookingCard extends StatelessWidget {
  final BookingModel booking;

  const _UpcomingBookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upcoming booking',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(
            booking.serviceName ?? 'Workshop service',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            booking.workshopName ?? 'Workshop',
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                color: AppColors.glowBlue,
                size: 16,
              ),
              const SizedBox(width: 8),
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
              TextButton(
                onPressed: () =>
                    context.read<BookingListCubit>().cancelBooking(booking.id),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () =>
                    context.push('/customer/bookings/${booking.id}'),
                child: const Text('View'),
              ),
            ],
          ),
        ],
      ),
    );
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
      onTap: () => context.push('/customer/bookings/create'),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.glowBlue.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: AppColors.glowBlue,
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
                SizedBox(height: 4),
                Text(
                  'Book trusted workshop care for your vehicle.',
                  style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_rounded, color: Colors.white),
        ],
      ),
    );
  }
}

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
            value: stats.vehiclesCount,
            label: l10n.myVehicles,
            onTap: () => context.go('/customer/vehicles'),
          ),
          (
            icon: Icons.calendar_today_rounded,
            value: stats.upcomingBookings,
            label: l10n.upcomingBookings,
            onTap: () => context.push('/customer/bookings'),
          ),
          (
            icon: Icons.work_outline_rounded,
            value: stats.serviceReminders,
            label: 'My Jobs',
            onTap: () => context.push('/customer/jobs'),
          ),
          (
            icon: Icons.store_rounded,
            value: -1,
            label: 'Find Workshop',
            onTap: () => context.go('/customer/workshops'),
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
            final delay = i * 0.15;
            final interval = Interval(
              delay,
              (delay + 0.6).clamp(0.0, 1.0),
              curve: Curves.easeOut,
            );
            return AnimatedBuilder(
              animation: _entryController,
              builder: (context, child) {
                final t = interval.transform(_entryController.value);
                return Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, 16 * (1 - t)),
                    child: child,
                  ),
                );
              },
              child: _DashboardGridCard(
                icon: card.icon,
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
  final int numericValue;
  final String label;
  final VoidCallback onTap;

  const _DashboardGridCard({
    required this.icon,
    required this.numericValue,
    required this.label,
    required this.onTap,
  });

  @override
  State<_DashboardGridCard> createState() => _DashboardGridCardState();
}

class _DashboardGridCardState extends State<_DashboardGridCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isNav = widget.numericValue < 0;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: GlassCard(
          padding: const EdgeInsets.all(15),
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.glowBlue.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(widget.icon, color: AppColors.glowBlue, size: 19),
              ),
              const Spacer(),
              if (isNav)
                const Text(
                  '→',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                )
              else
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: widget.numericValue),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOut,
                  builder: (context, value, _) => Text(
                    '$value',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              const SizedBox(height: 2),
              Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.035);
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
