import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/generated/app_localizations.dart';

enum _PhotoSource { photos, files, camera }

final _imagePicker = ImagePicker();

/// Shows the platform-appropriate photo-source picker (an iOS action sheet
/// or an Android bottom sheet) and returns the file the user picked, or
/// null if they cancelled at any step. Throws if the underlying picker
/// plugin fails — callers decide how to report that.
Future<File?> pickPhotoFile(BuildContext context, {required String title}) async {
  final l10n = S.of(context)!;
  final source = Platform.isIOS
      ? await showCupertinoModalPopup<_PhotoSource>(
          context: context,
          builder: (context) => CupertinoActionSheet(
            title: Text(title),
            actions: [
              CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context, _PhotoSource.photos),
                child: Text(l10n.photoSourcePhotos),
              ),
              CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context, _PhotoSource.files),
                child: Text(l10n.photoSourceFiles),
              ),
              CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context, _PhotoSource.camera),
                child: Text(l10n.photoSourceCamera),
              ),
            ],
            cancelButton: CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
          ),
        )
      : await showModalBottomSheet<_PhotoSource>(
          context: context,
          backgroundColor: context.appColors.card,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PhotoSourceTile(
                  icon: Icons.photo_library_outlined,
                  label: l10n.photoSourcePhotos,
                  onTap: () => Navigator.pop(context, _PhotoSource.photos),
                ),
                _PhotoSourceTile(
                  icon: Icons.folder_outlined,
                  label: l10n.photoSourceFiles,
                  onTap: () => Navigator.pop(context, _PhotoSource.files),
                ),
                _PhotoSourceTile(
                  icon: Icons.camera_alt_outlined,
                  label: l10n.photoSourceCamera,
                  onTap: () => Navigator.pop(context, _PhotoSource.camera),
                ),
              ],
            ),
          ),
        );
  if (source == null || !context.mounted) return null;

  switch (source) {
    case _PhotoSource.photos:
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      return image == null ? null : File(image.path);
    case _PhotoSource.camera:
      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1600,
      );
      return image == null ? null : File(image.path);
    case _PhotoSource.files:
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      );
      final path = result == null || result.files.isEmpty
          ? null
          : result.files.first.path;
      return path == null ? null : File(path);
  }
}

class _PhotoSourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PhotoSourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: context.appColors.glowBlue),
    title: Text(
      label,
      style: TextStyle(
        color: context.appColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
    onTap: onTap,
  );
}
