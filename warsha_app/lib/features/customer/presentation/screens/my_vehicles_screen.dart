import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/localization/arabic_digits.dart';
import 'package:warsha_app/core/localization/display_name.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/color_swatch.dart';
import 'package:warsha_app/core/utils/plate_format.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/brand_logo.dart';
import 'package:warsha_app/core/widgets/brand_logo_preloader.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/page_back_button.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/widgets/vehicle_image_fallback.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class MyVehiclesScreen extends StatefulWidget {
  const MyVehiclesScreen({super.key});

  @override
  State<MyVehiclesScreen> createState() => _MyVehiclesScreenState();
}

class _MyVehiclesScreenState extends State<MyVehiclesScreen> {
  String? _primaryVehicleId;
  late final StreamSubscription<RefreshDomain> _refreshSubscription;

  @override
  void initState() {
    super.initState();
    _primaryVehicleId = sl<SharedPreferences>().getString(
      AppConstants.primaryVehicleIdKey,
    );
    _refreshSubscription = sl<DomainRefreshNotifier>().changes
        .where((domain) => domain == RefreshDomain.vehicles)
        .listen((_) {
          if (mounted) context.read<VehicleListCubit>().loadVehicles();
        });
  }

  @override
  void dispose() {
    _refreshSubscription.cancel();
    super.dispose();
  }

  Future<void> _setPrimary(String vehicleId) async {
    await sl<SharedPreferences>().setString(
      AppConstants.primaryVehicleIdKey,
      vehicleId,
    );
    if (mounted) setState(() => _primaryVehicleId = vehicleId);
  }

  // The detail screen pops with `true` if the vehicle was deleted there —
  // this list has its own separate VehicleListCubit instance, so it won't
  // otherwise know to drop the deleted vehicle from view.
  Future<void> _openDetail(BuildContext context, String vehicleId) async {
    await context.push<bool>('/customer/vehicles/$vehicleId');
    if (context.mounted) {
      context.read<VehicleListCubit>().loadVehicles();
    }
  }

  Future<void> _openAddVehicle(BuildContext context) async {
    final savedVehicle = await context.push<VehicleModel>(
      '/customer/vehicles/add',
    );
    if (savedVehicle != null && context.mounted) {
      context.read<VehicleListCubit>().loadVehicles();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: context.appColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.appColors.gradientTop,
                    context.appColors.gradientMid,
                    context.appColors.gradientBottom,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(24, 18, 24, 8),
                    child: Row(
                      children: [
                        PageBackButton(),
                        Expanded(
                          child: Text(
                            l10n.myVehicles,
                            style: TextStyle(
                              color: context.appColors.textPrimary,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        PressScale(
                          onTap: () => _openAddVehicle(context),
                          scaleTo: 0.95,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: context.appColors.glowBlue,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: context.appColors.glowBlue.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.add_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  l10n.addVehicle,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TirePullToRefresh(
                      onRefresh: () =>
                          context.read<VehicleListCubit>().loadVehicles(),
                      child: BlocBuilder<VehicleListCubit, VehicleListState>(
                        builder: (context, state) => CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            if (state is VehicleListLoaded)
                              SliverToBoxAdapter(
                                child: BrandLogoPreloader(
                                  brandIds: state.vehicles.map(
                                    (vehicle) => vehicle.brandId,
                                  ),
                                ),
                              ),
                            _buildVehicleSliver(context, state, l10n),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleSliver(
    BuildContext context,
    VehicleListState state,
    S l10n,
  ) {
    if (state is VehicleListLoading) return _loadingSliver();
    if (state is VehicleListError) return _errorSliver(context, state, l10n);
    if (state is VehicleListLoaded) {
      return _loadedVehiclesSliver(context, state.vehicles, l10n);
    }
    return const SliverFillRemaining(hasScrollBody: false);
  }

  Widget _loadedVehiclesSliver(
    BuildContext context,
    List<VehicleModel> vehicles,
    S l10n,
  ) {
    if (vehicles.isEmpty) return _emptySliver(context, l10n);
    if (vehicles.length == 1) {
      return _singleVehicleSliver(context, vehicles.first);
    }
    return _vehicleSwiperSliver(context, vehicles);
  }

  Widget _loadingSliver() => SliverPadding(
    padding: const EdgeInsets.fromLTRB(24, 12, 24, 112),
    sliver: SliverList.separated(
      itemCount: 4,
      itemBuilder: (_, _) => SkeletonVehicleCard(),
      separatorBuilder: (_, _) => const SizedBox(height: 16),
    ),
  );

  Widget _errorSliver(BuildContext context, VehicleListError state, S l10n) =>
      SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.message,
                style: TextStyle(color: context.appColors.error),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () =>
                    context.read<VehicleListCubit>().loadVehicles(),
                child: Text(
                  l10n.retry,
                  style: TextStyle(color: context.appColors.glowBlue),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _emptySliver(BuildContext context, S l10n) => SliverFillRemaining(
    hasScrollBody: false,
    child: EmptyState(
      icon: Icons.directions_car_outlined,
      message: l10n.noVehiclesAddedYet,
      actionLabel: l10n.addVehicle,
      onAction: () => _openAddVehicle(context),
    ),
  );

  Widget _singleVehicleSliver(BuildContext context, VehicleModel vehicle) =>
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 112),
        sliver: SliverToBoxAdapter(
          child: _VehicleCard(
            vehicle: vehicle,
            isPrimary: false,
            showPrimaryBadge: false,
            onTap: () => _openDetail(context, vehicle.id),
            onSetPrimary: null,
          ),
        ),
      );

  Widget _vehicleSwiperSliver(
    BuildContext context,
    List<VehicleModel> vehicles,
  ) => SliverFillRemaining(
    hasScrollBody: false,
    child: _VehicleSwiper(
      vehicles: vehicles,
      primaryVehicleId: _primaryVehicleId,
      onSetPrimary: _setPrimary,
      onOpenDetail: (id) => _openDetail(context, id),
    ),
  );
}

// ── Horizontal swiper for multiple vehicles ─────────────────────────────────

class _VehicleSwiper extends StatefulWidget {
  final List<VehicleModel> vehicles;
  final String? primaryVehicleId;
  final ValueChanged<String> onSetPrimary;
  final ValueChanged<String> onOpenDetail;

  const _VehicleSwiper({
    required this.vehicles,
    required this.primaryVehicleId,
    required this.onSetPrimary,
    required this.onOpenDetail,
  });

  @override
  State<_VehicleSwiper> createState() => _VehicleSwiperState();
}

class _VehicleSwiperState extends State<_VehicleSwiper> {
  final _controller = PageController(viewportFraction: 0.92);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            onPageChanged: (i) => setState(() => _page = i),
            itemCount: widget.vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = widget.vehicles[index];
              return Padding(
                padding: EdgeInsets.fromLTRB(24, 12, 8, 12),
                child: _VehicleCard(
                  vehicle: vehicle,
                  isPrimary: vehicle.id == widget.primaryVehicleId,
                  showPrimaryBadge: true,
                  onTap: () => widget.onOpenDetail(vehicle.id),
                  onSetPrimary: () => widget.onSetPrimary(vehicle.id),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: 96, top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.vehicles.length, (i) {
              final isActive = i == _page;
              return AnimatedContainer(
                duration: Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                margin: EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? context.appColors.glowBlue
                      : context.appColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

// ── Vehicle card ─────────────────────────────────────────────────────────────

class _VehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  final bool isPrimary;
  final bool showPrimaryBadge;
  final VoidCallback onTap;
  final VoidCallback? onSetPrimary;

  const _VehicleCard({
    required this.vehicle,
    required this.isPrimary,
    required this.showPrimaryBadge,
    required this.onTap,
    required this.onSetPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final name =
        '${displayName(context, vehicle.brandName ?? '', vehicle.brandNameAr)} '
                '${displayName(context, vehicle.modelName ?? '', vehicle.modelNameAr)}'
            .trim();

    return PressScale(
      onTap: onTap,
      scaleTo: 0.98,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: GlassCard(
          padding: EdgeInsets.zero,
          borderRadius: BorderRadius.circular(24),
          borderColor: isPrimary
              ? context.appColors.glowBlue
              : context.appColors.border,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                height: 180,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (vehicle.imageUrl != null)
                      CachedNetworkImage(
                        imageUrl: vehicle.imageUrl!,
                        fit: BoxFit.cover,
                        memCacheWidth: 800,
                        placeholder: (_, _) => const SkeletonBox(
                          width: double.infinity,
                          height: 180,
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
                          colors: [Colors.transparent, Color(0x88000000)],
                        ),
                      ),
                    ),
                    if (showPrimaryBadge && isPrimary)
                      Positioned(top: 12, left: 12, child: _PrimaryBadge()),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16),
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
                          SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Text(
                            name.isEmpty ? l10n.yourVehicleFallback : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.appColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          localizeYear(context, vehicle.year),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: context.appColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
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
                              _Tag(
                                label: localizeColor(
                                  context,
                                  vehicle.colorName,
                                  vehicle.colorNameAr,
                                ),
                                swatchColor: swatch,
                              ),
                          ],
                        );
                      },
                    ),
                    if (showPrimaryBadge &&
                        !isPrimary &&
                        onSetPrimary != null) ...[
                      SizedBox(height: 12),
                      PressScale(
                        onTap: onSetPrimary,
                        scaleTo: 0.96,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.card,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: context.appColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_outline_rounded,
                                size: 14,
                                color: context.appColors.textMuted,
                              ),
                              SizedBox(width: 6),
                              Text(
                                l10n.setAsPrimary,
                                style: TextStyle(
                                  color: context.appColors.textMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

class _PrimaryBadge extends StatelessWidget {
  const _PrimaryBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: context.appColors.glowBlue,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: context.appColors.glowBlue.withValues(alpha: 0.5),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 13, color: Colors.white),
          SizedBox(width: 4),
          Text(
            S.of(context)!.primaryBadge,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color? swatchColor;
  const _Tag({required this.label, this.swatchColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.appColors.glowBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: context.appColors.glowBlue.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              // Falls back to a neutral gray dot when the color lookup has
              // no hex value set yet, so the tag still reads as "this is a
              // color" instead of silently dropping the swatch.
              color: swatchColor ?? context.appColors.textTertiary,
              shape: BoxShape.circle,
              border: Border.all(
                color: context.appColors.textPrimary.withValues(alpha: 0.15),
              ),
            ),
          ),
          SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: context.appColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
