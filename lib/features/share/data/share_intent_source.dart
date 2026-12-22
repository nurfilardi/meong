import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:meong/features/share/domain/shared_intent.dart';

/// Sumber share Android lewat receive_sharing_intent.
class ShareIntentSource {
  const ShareIntentSource();

  Stream<SharedIntentData> watch() {
    return ReceiveSharingIntent.instance.getMediaStream().map(_convert);
  }

  Future<SharedIntentData> initial() async {
    try {
      final items = await ReceiveSharingIntent.instance.getInitialMedia();
      await ReceiveSharingIntent.instance.reset();
      return _convert(items);
    } catch (_) {
      return const SharedIntentData();
    }
  }

  SharedIntentData _convert(List<SharedMediaFile> items) {
    final files = <SharedFileInput>[];
    String? text;
    for (final item in items) {
      switch (item.type) {
        case SharedMediaType.text:
        case SharedMediaType.url:
          final value = item.path.trim();
          if (value.isNotEmpty && text == null) text = value;
        case SharedMediaType.image:
        case SharedMediaType.video:
        case SharedMediaType.file:
          final path = item.path.trim();
          if (path.isEmpty) continue;
          files.add(
            SharedFileInput(
              path: path,
              name: _basename(path),
              mimeType: item.mimeType,
            ),
          );
      }
    }
    return SharedIntentData(files: files, text: text);
  }

  String _basename(String path) {
    final clean = path.split('?').first;
    final segments = clean.split('/').where((part) => part.isNotEmpty);
    if (segments.isEmpty) return 'file';
    return Uri.decodeComponent(segments.last);
  }
}
