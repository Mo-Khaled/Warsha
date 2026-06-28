import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class LookupsHubScreen extends StatelessWidget {
  const LookupsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(l10n.lookups, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  _LookupTile(icon: Icons.directions_car, label: l10n.brandsAndModels,
                      onTap: () => context.push('/admin/lookups/brands')),
                  _LookupTile(icon: Icons.palette, label: l10n.colors,
                      onTap: () => context.push('/admin/lookups/colors')),
                  _LookupTile(icon: Icons.build, label: l10n.services,
                      onTap: () => context.push('/admin/lookups/services')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LookupTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _LookupTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 40, height: 40,
          decoration: const BoxDecoration(color: Color(0xFFEFF4FF), shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: const Color(0xFF2563EB)),
        ),
        title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
        onTap: onTap,
      ),
    );
  }
}
