import 'package:share_plus/share_plus.dart';

/// Opens the OS share sheet with [text]. Thin wrapper around
/// [SharePlus.instance.share] so callers don't need to know the
/// [ShareParams] boilerplate.
Future<void> shareText(String text) {
  return SharePlus.instance.share(ShareParams(text: text));
}
