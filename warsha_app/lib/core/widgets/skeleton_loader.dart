import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.appColors.card,
      highlightColor: context.appColors.cardHighlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.appColors.card,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class SkeletonCard extends StatelessWidget {
  final double height;

  const SkeletonCard({super.key, this.height = 156});

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(width: double.infinity, height: height, radius: 20);
  }
}

class SkeletonVehicleCard extends StatelessWidget {
  SkeletonVehicleCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(width: double.infinity, height: 300, radius: 20);
  }
}

/// A skeleton list item resembling a card with an avatar, two text lines, and
/// a badge ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â used as a loading placeholder in list screens.
class SkeletonListItem extends StatelessWidget {
  const SkeletonListItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.appColors.card,
      highlightColor: context.appColors.cardHighlight,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.appColors.card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: context.appColors.cardHighlight,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.appColors.cardHighlight,
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    height: 11,
                    width: 140,
                    decoration: BoxDecoration(
                      color: context.appColors.cardHighlight,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),
            Container(
              height: 24,
              width: 64,
              decoration: BoxDecoration(
                color: context.appColors.cardHighlight,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
