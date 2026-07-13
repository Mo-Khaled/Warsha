import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final double size;

  RatingStars({super.key, required this.rating, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(Icons.star, color: context.appColors.warning, size: size);
        } else if (index < rating) {
          return Icon(Icons.star_half, color: context.appColors.warning, size: size);
        }
        return Icon(Icons.star_border, color: context.appColors.warning, size: size);
      }),
    );
  }
}
