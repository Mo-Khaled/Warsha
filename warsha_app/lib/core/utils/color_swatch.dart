import 'package:flutter/material.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';

/// Resolves the admin-set hex value for a vehicle color lookup entry into a
/// [Color], for rendering a swatch dot. Returns null (no fake color) when
/// there's no match or the color hasn't been given a hex value yet.
Color? resolveColorSwatch(String? colorId, LookupState lookup) {
  if (colorId == null) return null;
  final match = lookup.colors.cast<LookupModel?>().firstWhere(
    (c) => c?.id == colorId,
    orElse: () => null,
  );
  return parseHexColor(match?.hexValue);
}

/// Parses a "#RRGGBB" or "#AARRGGBB" hex string into a [Color]. Returns null
/// for anything null/malformed rather than guessing.
Color? parseHexColor(String? hex) {
  if (hex == null || hex.isEmpty) return null;
  var normalized = hex.trim();
  if (normalized.startsWith('#')) normalized = normalized.substring(1);
  if (normalized.length == 6) normalized = 'FF$normalized';
  if (normalized.length != 8) return null;
  final value = int.tryParse(normalized, radix: 16);
  return value == null ? null : Color(value);
}
