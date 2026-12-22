import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:meong/core/utils/formatters.dart';
import 'package:meong/design_system/components/media_badge.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:video_player/video_player.dart';

/// Thumbnail video: frame pertama asli + durasi.
class VideoThumbnail extends StatefulWidget {
  const VideoThumbnail({super.key, required this.url});

  final String url;

  @override
  State<VideoThumbnail> createState() => _VideoThumbnailState();
}

class _VideoThumbnailState extends State<VideoThumbnail> {
  VideoPlayerController? _controller;
  double _aspectRatio = 1;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  Future<void> _init() async {
    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.url),
      );
      _controller = controller;
      await controller.initialize();
      if (!mounted || !identical(_controller, controller)) return;
      await controller.seekTo(Duration.zero);
      await controller.pause();
      if (!mounted || !identical(_controller, controller)) return;
      final ratio = controller.value.aspectRatio;
      setState(() {
        _aspectRatio = ratio.isFinite && ratio > 0
            ? ratio.clamp(0.55, 1.9).toDouble()
            : 1;
      });
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      unawaited(controller.dispose().catchError((_) {}));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = _controller;
    final initialized = controller?.value.isInitialized ?? false;
    final duration = initialized ? controller!.value.duration : Duration.zero;
    final showDuration = duration.inMilliseconds > 0;

    return AspectRatio(
      aspectRatio: _aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: palette.bg),
          if (initialized)
            VideoPlayer(controller!)
          else if (_error)
            Center(
              child: Icon(
                Icons.videocam_off_outlined,
                size: 34,
                color: palette.mute,
              ),
            )
          else
            Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: palette.accent,
                ),
              ),
            ),
          if (!_error)
            Center(
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.ink.withValues(alpha: 0.66),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 30,
                  color: palette.bg,
                ),
              ),
            ),
          if (showDuration)
            Positioned(
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: MediaBadge(label: Formatters.duration(duration)),
            ),
        ],
      ),
    );
  }
}
