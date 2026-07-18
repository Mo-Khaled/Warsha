import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

/// Shows the app's in-app rationale dialog before the OS permission prompt,
/// rather than surprising the user with a bare system dialog. Returns true
/// only if the user agreed AND the OS granted the permission.
Future<bool> requestLocationPermissionWithRationale(
  BuildContext context,
) async {
  final l10n = S.of(context)!;
  final shouldRequest = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: context.appColors.card,
      title: Text(
        l10n.allowLocationAccessTitle,
        style: TextStyle(color: context.appColors.textPrimary),
      ),
      content: Text(
        l10n.allowLocationAccessBody,
        style: TextStyle(color: context.appColors.textMuted),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(
            l10n.notNow,
            style: TextStyle(color: context.appColors.textMuted),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            l10n.enableLocationAction,
            style: TextStyle(color: context.appColors.glowBlue),
          ),
        ),
      ],
    ),
  );
  if (shouldRequest != true || !context.mounted) return false;

  final requested = await Geolocator.requestPermission();
  return requested == LocationPermission.always ||
      requested == LocationPermission.whileInUse;
}

/// Marks the location prompt as already handled when the OS has a decision
/// (granted or permanently denied). Does NOT show a dialog — the Workshops
/// screen owns the one-time in-app prompt so the user is only asked once.
Future<void> maybePromptLocationPermissionOnStartup(
  BuildContext context,
) async {
  final prefs = sl<SharedPreferences>();
  if (prefs.getBool(AppConstants.locationPromptShownKey) ?? false) return;

  try {
    final permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.denied) {
      // Already decided (granted or permanently denied) — nothing to prompt.
      await prefs.setBool(AppConstants.locationPromptShownKey, true);
    }
  } catch (_) {
    // Manifest/platform errors are handled when Workshops requests location.
  }
}
