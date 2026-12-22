import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Salin dan bagikan teks lewat sistem.
abstract final class ClipboardShare {
  static Future<void> copy(String value) {
    return Clipboard.setData(ClipboardData(text: value));
  }

  static Future<void> share(
    String value, {
    String? subject,
    Rect? origin,
  }) async {
    await SharePlus.instance.share(
      ShareParams(text: value, subject: subject, sharePositionOrigin: origin),
    );
  }
}
