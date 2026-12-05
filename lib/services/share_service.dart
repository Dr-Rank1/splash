import 'package:flutter/services.dart';

/// Native Android Share Sheet bridge for Trick-Shot Postcard PNGs and Lab Codes.
class ShareService {
  ShareService._();

  static const MethodChannel _channel =
      MethodChannel('com.midnightgames.midnight_splash/share');

  static Future<bool> shareText(String text) async {
    try {
      final res = await _channel.invokeMethod<bool>('shareText', {'text': text});
      return res ?? true;
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    }
  }

  static Future<bool> sharePng(Uint8List bytes, String caption) async {
    try {
      final res = await _channel.invokeMethod<bool>(
        'sharePng',
        {'bytes': bytes, 'text': caption},
      );
      return res ?? true;
    } catch (_) {
      return false;
    }
  }
}
