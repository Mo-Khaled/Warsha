import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

/// Circular user avatar: shows [photoUrl] when set and loads successfully,
/// otherwise falls back to the first letter(s) of [name] on a gradient
/// circle — the same fallback look used across the app before a real photo
/// exists or while one fails to load.
class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final String name;
  final double size;

  const UserAvatar({
    super.key,
    required this.photoUrl,
    required this.name,
    this.size = 46,
  });

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.appColors.glowBlue, const Color(0xFF1E40AF)],
        ),
        boxShadow: [
          BoxShadow(
            color: context.appColors.glowBlue.withValues(alpha: 0.35),
            blurRadius: size * 0.26,
            offset: Offset(0, size * 0.09),
          ),
        ],
      ),
      child: ClipOval(
        child: url != null && url.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => _Initials(name: name, size: size),
              )
            : _Initials(name: name, size: size),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  final String name;
  final double size;

  const _Initials({required this.name, required this.size});

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.isEmpty || parts.first.isEmpty
        ? 'W'
        : parts.length == 1
        ? parts.first.characters.first.toUpperCase()
        : '${parts.first.characters.first}${parts.last.characters.first}'
              .toUpperCase();

    return Center(
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.35,
        ),
      ),
    );
  }
}
