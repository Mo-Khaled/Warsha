import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/localization/arabic_digits.dart';
import 'package:warsha_app/core/localization/display_name.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/color_swatch.dart';
import 'package:warsha_app/core/utils/share_helper.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/brand_logo.dart';
import 'package:warsha_app/core/widgets/brand_logo_preloader.dart';
import 'package:warsha_app/core/widgets/egyptian_plate_widget.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_loading_indicator.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_detail_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class VehicleDetailScreen extends StatefulWidget {
  const VehicleDetailScreen({super.key});

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  bool _isDeleting = false;

  void _shareVehicle(VehicleModel vehicle) {
    final name =
        '${displayName(context, vehicle.brandName ?? '', vehicle.brandNameAr)} '
                '${displayName(context, vehicle.modelName ?? '', vehicle.modelNameAr)}'
            .trim();
    final plateLine = vehicle.plateNumber != null
        ? '\n${vehicle.plateNumber}'
        : '';
    final l10n = S.of(context)!;
    shareText(
      '${l10n.shareVehicleIntro}\n$name (${vehicle.year})$plateLine\nhttps://warshaeg.app',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return BlocBuilder<VehicleDetailCubit, VehicleDetailState>(
      builder: (context, state) {
        final title = state is VehicleDetailLoaded
            ? '${displayName(context, state.vehicle.brandName ?? '', state.vehicle.brandNameAr)} '
                      '${displayName(context, state.vehicle.modelName ?? '', state.vehicle.modelNameAr)}'
                  .trim()
            : l10n.vehicleDetailsTitle;

        return DarkScaffold(
          title: title,
          actions: [
            if (state is VehicleDetailLoaded) ...[
              IconButton(
                icon: Icon(
                  Icons.ios_share_rounded,
                  color: context.appColors.glowBlue,
                  size: 22,
                ),
                onPressed: () => _shareVehicle(state.vehicle),
              ),
              IconButton(
                icon: Icon(
                  Icons.edit_outlined,
                  color: context.appColors.glowBlue,
                  size: 22,
                ),
                onPressed: _isDeleting ? null : () => _openEdit(state.vehicle),
              ),
              IconButton(
                icon: _isDeleting
                    ? TireLoadingIndicator(
                        size: 20,
                        color: context.appColors.error,
                      )
                    : Icon(
                        Icons.delete_outline_rounded,
                        color: context.appColors.error,
                        size: 22,
                      ),
                onPressed: _isDeleting
                    ? null
                    : () => _confirmDelete(state.vehicle.id),
              ),
            ],
          ],
          body: _buildBody(state),
        );
      },
    );
  }

  Future<void> _openEdit(VehicleModel vehicle) async {
    final savedVehicle = await context.push<VehicleModel>(
      '/customer/vehicles/add',
      extra: vehicle,
    );
    if (savedVehicle != null && mounted) {
      context.read<VehicleDetailCubit>().loadVehicle(savedVehicle.id);
    }
  }

  Future<void> _confirmDelete(String vehicleId) async {
    final l10n = S.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.deleteVehicleTitle,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.deleteVehiclePermanentWarning,
          style: TextStyle(color: context.appColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.cancel,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.delete,
              style: TextStyle(
                color: context.appColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    final errorMessage = await context.read<VehicleDetailCubit>().deleteVehicle(
      vehicleId,
    );
    if (!mounted) return;

    if (errorMessage == null) {
      // Tell the My Vehicles list (a separate screen/cubit instance) that a
      // vehicle was removed, so it knows to reload instead of showing a
      // deleted vehicle until the user manually refreshes.
      context.pop(true);
      return;
    }

    setState(() => _isDeleting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: context.appColors.error,
      ),
    );
  }

  Widget _buildBody(VehicleDetailState state) {
    if (state is VehicleDetailLoading) return LoadingIndicator();
    if (state is VehicleDetailError) {
      return Center(
        child: Text(
          state.message,
          style: TextStyle(color: context.appColors.error),
        ),
      );
    }
    if (state is VehicleDetailLoaded) {
      final v = state.vehicle;
      final plateParts = v.plateNumber?.split(' ');
      final plateLetters = plateParts != null && plateParts.isNotEmpty
          ? plateParts[0]
          : '';
      final plateNumbers = plateParts != null && plateParts.length > 1
          ? plateParts[1]
          : '';
      return TirePullToRefresh(
        onRefresh: () => context.read<VehicleDetailCubit>().loadVehicle(v.id),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrandLogoPreloader(brandIds: [v.brandId]),
              // ── Vehicle image / fallback ─────────────────────────────
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 200,
                  child: v.imageUrl != null
                      ? Image.network(
                          v.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _VehicleFallback(),
                        )
                      : const _VehicleFallback(),
                ),
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${displayName(context, v.brandName ?? '', v.brandNameAr)} '
                              '${displayName(context, v.modelName ?? '', v.modelNameAr)}'
                          .trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (v.brandName != null && v.brandName!.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    BrandLogo(
                      brandName: displayName(
                        context,
                        v.brandName!,
                        v.brandNameAr,
                      ),
                      brandId: v.brandId,
                      size: 26,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ],
                ),
              if (v.plateNumber != null) ...[
                SizedBox(height: 16),
                Center(
                  child: EgyptianPlateWidget(
                    letters: plateLetters,
                    numbers: plateNumbers,
                    type: EgyptianPlateTypeX.fromApiKey(v.plateType),
                    width: 150,
                  ),
                ),
              ],
              SizedBox(height: 20),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.of(context)!.specifications,
                      style: TextStyle(
                        color: context.appColors.textTertiary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: S.of(context)!.year,
                      value: localizeYear(context, v.year),
                    ),
                  _DetailRow(
                    icon: Icons.palette_outlined,
                    label: S.of(context)!.color,
                    value: v.colorName == null
                        ? '—'
                        : localizeColor(
                            context,
                            v.colorName,
                            v.colorNameAr,
                          ),
                    colorSwatch: parseHexColor(v.colorHexValue),
                    showColorSwatch: v.colorName != null,
                  ),
                    _DetailRow(
                      icon: Icons.settings_outlined,
                      label: S.of(context)!.transmissionType,
                      value: v.transmissionTypeName == null
                          ? '—'
                          : localizeTransmission(
                              context,
                              v.transmissionTypeName,
                            ),
                      isLast: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return SizedBox.shrink();
  }
}

class _VehicleFallback extends StatelessWidget {
  const _VehicleFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111827), context.appColors.glowBlue],
        ),
      ),
      child: Icon(
        Icons.directions_car_rounded,
        size: 64,
        color: Colors.white.withValues(alpha: 0.54),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;
  final Color? colorSwatch;
  final bool showColorSwatch;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
    this.colorSwatch,
    this.showColorSwatch = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 18, color: context.appColors.textTertiary),
              SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: context.appColors.textMuted,
                ),
              ),
              Spacer(),
              if (showColorSwatch) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colorSwatch ?? context.appColors.textTertiary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.appColors.textPrimary.withValues(
                        alpha: 0.15,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 6),
              ],
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: context.appColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            color: context.appColors.border.withValues(alpha: 0.5),
          ),
      ],
    );
  }
}
