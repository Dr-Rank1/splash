import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Cross-platform share sheet bridge (`share_plus`) for Postcard PNGs and Lab Codes.
class ShareService {
  ShareService._();

  static Future<bool> shareText(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
      return true;
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    }
  }

  static Future<bool> sharePng(Uint8List bytes, String caption) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'image/png',
              name: 'splash_postcard.png',
            ),
          ],
          text: caption,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
