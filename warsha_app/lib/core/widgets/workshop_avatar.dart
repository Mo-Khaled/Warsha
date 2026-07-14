import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:warsha_app/core/widgets/monogram_avatar.dart';

/// A small workshop "logo" — the workshop's first uploaded photo if one
/// exists, otherwise an honest monogram placeholder (no workshops currently
/// have a dedicated logo field, so the first photo doubles as one).
class WorkshopAvatar extends StatelessWidget {
  final String name;
  final List<String>? photos;
  final double size;
  final BorderRadius borderRadius;

  const WorkshopAvatar({
    super.key,
    required this.name,
    this.photos,
    this.size = 40,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
  });

  @override
  Widget build(BuildContext context) {
    final photoUrl = photos?.firstOrNull;
    if (photoUrl == null || photoUrl.isEmpty) {
      return MonogramAvatar(
        name: name,
        size: size,
        borderRadius: borderRadius,
      );
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: CachedNetworkImage(
        imageUrl: photoUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: (size * 2).round(),
        memCacheHeight: (size * 2).round(),
        placeholder: (_, _) =>
            MonogramAvatar(name: name, size: size, borderRadius: borderRadius),
        errorWidget: (_, _, _) =>
            MonogramAvatar(name: name, size: size, borderRadius: borderRadius),
      ),
    );
  }
}
