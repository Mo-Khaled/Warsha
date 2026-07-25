import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/brand_logo.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';

/// Warms the image cache for only the brands attached to the customer's
/// vehicles. It is intentionally invisible and safe to mount in more than
/// one vehicle surface.
class BrandLogoPreloader extends StatefulWidget {
  final Iterable<String?> brandIds;

  @visibleForTesting
  final void Function(String imageUrl)? preloadImage;

  const BrandLogoPreloader({
    super.key,
    required this.brandIds,
    this.preloadImage,
  });

  @override
  State<BrandLogoPreloader> createState() => _BrandLogoPreloaderState();
}

class _BrandLogoPreloaderState extends State<BrandLogoPreloader> {
  final Set<String> _preloadedUrls = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _preload());
  }

  @override
  void didUpdateWidget(covariant BrandLogoPreloader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!setEquals(oldWidget.brandIds.toSet(), widget.brandIds.toSet())) {
      _preload();
    }
  }

  void _preload() {
    if (!mounted) return;

    final vehicleBrandIds = widget.brandIds
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet();
    if (vehicleBrandIds.isEmpty) return;

    final logoUrls = context
        .read<LookupCubit>()
        .state
        .brands
        .where((brand) => vehicleBrandIds.contains(brand.id))
        .map((brand) => brand.logoUrl)
        .whereType<String>()
        .where((url) => url.isNotEmpty)
        .toSet();

    final preloadImage = widget.preloadImage ?? BrandLogo.preload;
    for (final logoUrl in logoUrls) {
      if (_preloadedUrls.add(logoUrl)) preloadImage(logoUrl);
    }
  }

  @override
  Widget build(BuildContext context) => BlocListener<LookupCubit, LookupState>(
    listenWhen: (previous, current) => previous.brands != current.brands,
    listener: (_, _) => _preload(),
    child: const SizedBox.shrink(),
  );
}
