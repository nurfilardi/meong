import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/audio_artwork.dart';
import 'package:meong/design_system/components/other_file_artwork.dart';
import 'package:meong/design_system/components/remote_image.dart';
import 'package:meong/design_system/components/video_thumbnail.dart';

enum FileVisualKind { image, video, audio, other }

/// Preview media asli untuk grid: foto, frame video, atau artwork bawaan.
class FilePreview extends StatefulWidget {
  const FilePreview({
    super.key,
    required this.url,
    required this.kind,
    this.extension,
  });

  final String url;
  final FileVisualKind kind;
  final String? extension;

  @override
  State<FilePreview> createState() => _FilePreviewState();
}

class _FilePreviewState extends State<FilePreview> {
  AudioPlayer? _audio;
  StreamSubscription<Duration>? _durationSub;
  Duration? _audioDuration;

  @override
  void initState() {
    super.initState();
    _startMedia();
  }

  @override
  void didUpdateWidget(covariant FilePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url || oldWidget.kind != widget.kind) {
      _disposeMedia();
      _audioDuration = null;
      _startMedia();
    }
  }

  void _startMedia() {
    if (widget.kind == FileVisualKind.audio) _startAudio();
  }

  void _startAudio() {
    try {
      final player = AudioPlayer();
      _audio = player;
      _durationSub = player.onDurationChanged.listen(
        (duration) {
          if (mounted && identical(_audio, player)) {
            setState(() => _audioDuration = duration);
          }
        },
        onError: (_) {},
      );
      unawaited(player.setSourceUrl(widget.url).catchError((_) {}));
    } catch (_) {
      // Audio tidak tersedia: artwork tetap tampil tanpa durasi.
    }
  }

  void _disposeMedia() {
    _durationSub?.cancel();
    _durationSub = null;
    final audio = _audio;
    _audio = null;
    if (audio != null) unawaited(audio.dispose().catchError((_) {}));
  }

  @override
  void dispose() {
    _disposeMedia();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.kind) {
      FileVisualKind.image => RemoteImage(
        url: widget.url,
        fit: BoxFit.cover,
        initialAspectRatio: 0.75,
        minAspectRatio: 0.55,
        maxAspectRatio: 1.9,
        cacheWidth: 900,
      ),
      FileVisualKind.video => VideoThumbnail(url: widget.url),
      FileVisualKind.audio => AspectRatio(
        aspectRatio: 1,
        child: AudioArtwork(
          extension: widget.extension,
          duration: _audioDuration,
        ),
      ),
      FileVisualKind.other => AspectRatio(
        aspectRatio: 1.15,
        child: OtherFileArtwork(extension: widget.extension),
      ),
    };
  }
}
