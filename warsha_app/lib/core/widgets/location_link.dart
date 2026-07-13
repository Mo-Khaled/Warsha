import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationLink extends StatelessWidget {
  final String address;
  final double? latitude;
  final double? longitude;

  LocationLink({
    super.key,
    required this.address,
    this.latitude,
    this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.location_on, size: 16, color: context.appColors.textTertiary),
            SizedBox(width: 4),
            Expanded(
              child: Text(
                address,
                style: TextStyle(fontSize: 14, color: context.appColors.textTertiary),
              ),
            ),
          ],
        ),
        SizedBox(height: 6),
        GestureDetector(
          onTap: _openInMaps,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.map_outlined, size: 16, color: context.appColors.glowBlue),
              SizedBox(width: 4),
              Text(
                'View on Google Maps',
                style: TextStyle(
                  fontSize: 13,
                  color: context.appColors.glowBlue,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.open_in_new, size: 12, color: context.appColors.glowBlue),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openInMaps() async {
    final Uri uri;
    if (latitude != null && longitude != null) {
      uri = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
    } else {
      uri = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}');
    }
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
