import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:meong/core/utils/formatters.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';
import 'package:video_player/video_player.dart';

/// Pemutar video langsung di dalam aplikasi.
class FileDetailVideo extends StatefulWidget {
  const FileDetailVideo({
    super.key,
    required this.url,
    this.onDuration,
  });

  final String url;
  final ValueChanged<Duration>? onDuration;

  @override
  State<FileDetailVideo> createState() => _FileDetailVideoState();
}

class _FileDetailVideoState extends State<FileDetailVideo> {
  VideoPlayerController? _controller;
  bool _loading = true;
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
      if (!mounted || !identical(_controller, controller)) return;
      controller.addListener(_onTick);
      final duration = controller.value.duration;
      if (duration.inMilliseconds > 0) widget.onDuration?.call(duration);
      setState(() => _loading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = true;
        });
      }
    }
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  Future<void> _toggle() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final value = controller.value;
      if (value.isPlaying) {
        await controller.pause();
      } else {
        if (value.duration > Duration.zero &&
            value.position >= value.duration) {
          await controller.seekTo(Duration.zero);
        }
        await controller.play();
      }
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      controller.removeListener(_onTick);
      unawaited(controller.dispose().catchError((_) {}));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final controller = _controller;
    final initialized = controller?.value.isInitialized ?? false;

    if (_error || !initialized) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: palette.bg,
          child: Center(
            child: _loading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: palette.accent,
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.videocam_off_outlined,
                        size: 34,
                        color: palette.mute,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.errorNetwork,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: palette.mute),
                      ),
                    ],
                  ),
          ),
        ),
      );
    }

    final value = controller!.value;
    final ratio = value.aspectRatio.clamp(0.65, 1.9).toDouble();
    final duration = value.duration;
    final position = value.position;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 380),
            child: AspectRatio(
              aspectRatio: ratio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: palette.bg),
                  VideoPlayer(controller),
                  Center(
                    child: GestureDetector(
                      onTap: _toggle,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: palette.ink.withValues(alpha: 0.68),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          value.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 36,
                          color: palette.bg,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            IconButton(
              onPressed: _toggle,
              color: palette.ink,
              icon: Icon(
                value.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
            Expanded(
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: true,
                colors: VideoProgressColors(
                  playedColor: palette.accent,
                  bufferedColor: palette.line,
                  backgroundColor: palette.line,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '${Formatters.duration(position)} / '
              '${Formatters.duration(duration)}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: palette.mute),
            ),
          ],
        ),
      ],
    );
  }
}
