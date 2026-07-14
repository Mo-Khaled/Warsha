import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/widgets/monogram_avatar.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';

/// A vehicle brand logo — resolved by joining against the globally-provided
/// [LookupCubit]'s brand list (admin-managed logos), falling back to an
/// honest monogram placeholder when no logo has been uploaded yet.
class BrandLogo extends StatelessWidget {
  final String brandName;
  final String? brandId;
  final double size;
  final BorderRadius borderRadius;

  const BrandLogo({
    super.key,
    required this.brandName,
    this.brandId,
    this.size = 40,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
  });

  @override
  Widget build(BuildContext context) {
    final brands = context.watch<LookupCubit>().state.brands;
    final brand = brands.cast<LookupModel?>().firstWhere(
      (b) => brandId != null ? b?.id == brandId : b?.name == brandName,
      orElse: () => null,
    );
    final logoUrl = brand?.logoUrl;

    if (logoUrl == null || logoUrl.isEmpty) {
      return MonogramAvatar(
        name: brandName,
        size: size,
        borderRadius: borderRadius,
      );
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: CachedNetworkImage(
        imageUrl: logoUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: (size * 2).round(),
        memCacheHeight: (size * 2).round(),
        placeholder: (_, _) =>
            MonogramAvatar(name: brandName, size: size, borderRadius: borderRadius),
        errorWidget: (_, _, _) =>
            MonogramAvatar(name: brandName, size: size, borderRadius: borderRadius),
      ),
    );
  }
}
