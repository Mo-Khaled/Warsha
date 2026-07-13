import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Saves CSV [bytes] to a temp file and opens the OS share sheet so the user
/// can save/send it — there's no in-app CSV viewer, sharing is the simplest
/// way to get the export off the device.
Future<void> shareCsv(Uint8List bytes, String filename) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$filename');
  await file.writeAsBytes(bytes);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path, mimeType: 'text/csv')], fileNameOverrides: [filename]),
  );
}
