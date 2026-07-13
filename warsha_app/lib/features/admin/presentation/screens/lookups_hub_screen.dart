import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class LookupsHubScreen extends StatelessWidget {
  const LookupsHubScreen({super.key});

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
                    padding: EdgeInsets.only(top: 20, bottom: 8),
                    child: Text(
                      l10n.lookups,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20, 8, 20, 100),
                      children: [
                        _LookupTile(
                          icon: Icons.directions_car_rounded,
                          label: l10n.brandsAndModels,
                          color: context.appColors.glowBlue,
                          onTap: () => context.push('/admin/lookups/brands'),
                        ),
                        SizedBox(height: 12),
                        _LookupTile(
                          icon: Icons.palette_rounded,
                          label: l10n.colors,
                          color: context.appColors.purple,
                          onTap: () => context.push('/admin/lookups/colors'),
                        ),
                        const SizedBox(height: 12),
                        _LookupTile(
                          icon: Icons.build_rounded,
                          label: l10n.services,
                          color: const Color(0xFF059669),
                          onTap: () => context.push('/admin/lookups/services'),
                        ),
                      ],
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
}

class _LookupTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _LookupTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: context.appColors.textDisabled,
          ),
        ],
      ),
    );
  }
}
