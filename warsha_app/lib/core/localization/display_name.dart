import 'package:flutter/widgets.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';

/// Returns [nameAr] when the app is in Arabic and it's been set; otherwise
/// [fullName]. A person's name can't be reliably auto-translated, so this
/// only ever shows what the user typed themselves.
String displayName(BuildContext context, String fullName, String? nameAr) {
  if (Localizations.localeOf(context).languageCode == 'ar' &&
      (nameAr?.isNotEmpty ?? false)) {
    return nameAr!;
  }
  return fullName;
}

/// The vehicle's brand and model, each localized independently via
/// [displayName] (e.g. an Arabic brand name paired with an English model).
String vehicleDisplayName(BuildContext context, VehicleModel vehicle) {
  final brand = displayName(
    context,
    vehicle.brandName ?? '',
    vehicle.brandNameAr,
  );
  final model = displayName(
    context,
    vehicle.modelName ?? '',
    vehicle.modelNameAr,
  );
  return '$brand $model'.trim();
}
