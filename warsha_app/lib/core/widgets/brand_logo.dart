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
  static const _cacheDimension = 96;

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

  /// Returns the provider shared by visible brand logos and the background
  /// preloader. Keeping its decode dimensions stable lets both use Flutter's
  /// in-memory image cache for the same logo URL.
  static CachedNetworkImageProvider imageProvider(String imageUrl) =>
      CachedNetworkImageProvider(
        imageUrl,
        maxWidth: _cacheDimension,
        maxHeight: _cacheDimension,
      );

  /// Starts a logo request without rendering it. The underlying provider uses
  /// the same disk and memory caches as [CachedNetworkImage].
  static void preload(String imageUrl) {
    final stream = imageProvider(imageUrl).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (_, _) => stream.removeListener(listener),
      onError: (_, _) {
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
  }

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
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Center(
            child: CachedNetworkImage(
              imageUrl: logoUrl,
              width: size,
              height: size,
              fit: BoxFit.contain,
              memCacheWidth: _cacheDimension,
              memCacheHeight: _cacheDimension,
              fadeInDuration: Duration.zero,
              fadeOutDuration: Duration.zero,
              placeholder: (_, _) => MonogramAvatar(
                name: brandName,
                size: size,
                borderRadius: borderRadius,
              ),
              errorWidget: (_, _, _) => MonogramAvatar(
                name: brandName,
                size: size,
                borderRadius: borderRadius,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
