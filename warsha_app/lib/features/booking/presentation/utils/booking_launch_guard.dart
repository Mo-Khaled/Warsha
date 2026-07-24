import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/features/vehicle/data/repositories/vehicle_repository.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

/// Checks vehicle ownership before starting booking navigation. Keeping this
/// guard at the launch point prevents a brief, misleading Create Booking page.
class BookingLaunchGuard {
  static Future<void> start(BuildContext context, String workshopId) async {
    final result = await sl<VehicleRepository>().getVehicles();
    if (!context.mounted) return;

    result.fold(
      (failure) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message))),
      (vehicles) {
        if (vehicles.isNotEmpty) {
          context.push('/customer/bookings/create', extra: workshopId);
          return;
        }
        _showAddVehiclePrompt(context);
      },
    );
  }

  static Future<void> _showAddVehiclePrompt(BuildContext context) {
    final l10n = S.of(context)!;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogContext.appColors.card,
        title: Text(
          l10n.addVehicle,
          style: TextStyle(color: dialogContext.appColors.textPrimary),
        ),
        content: Text(
          l10n.addVehicleFirstToBook,
          style: TextStyle(color: dialogContext.appColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => dialogContext.pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              dialogContext.pop();
              context.push('/customer/vehicles/add');
            },
            child: Text(l10n.addVehicle),
          ),
        ],
      ),
    );
  }
}
