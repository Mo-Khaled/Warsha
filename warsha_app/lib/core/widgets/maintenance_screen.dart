import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

class MaintenanceScreen extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  MaintenanceScreen({super.key, this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      body: DecoratedBox(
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
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: context.appColors.glowBlue.withValues(alpha: 0.13),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.build_circle_outlined,
                      size: 36,
                      color: context.appColors.glowBlue,
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Warsha is under maintenance',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.appColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    message ??
                        "We're performing scheduled maintenance. Please check back soon.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.appColors.textMuted,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  OutlinedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
