import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/core/utils/formatters.dart';
import 'package:meong/design_system/components/audio_artwork.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

/// Pemutar audio dengan artwork bawaan aplikasi.
class FileDetailAudio extends StatefulWidget {
  const FileDetailAudio({
    super.key,
    required this.url,
    required this.name,
    this.extension,
    this.onDuration,
  });

  final String url;
  final String name;
  final String? extension;
  final ValueChanged<Duration>? onDuration;

  @override
  State<FileDetailAudio> createState() => _FileDetailAudioState();
}

class _FileDetailAudioState extends State<FileDetailAudio> {
  late final AudioPlayer _player;
  final List<StreamSubscription<dynamic>> _subs = [];
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _playing = false;
  bool _started = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _subs.add(
      _player.onDurationChanged.listen((duration) {
        if (!mounted) return;
        setState(() => _duration = duration);
        if (duration.inMilliseconds > 0) widget.onDuration?.call(duration);
      }),
    );
    _subs.add(
      _player.onPositionChanged.listen((position) {
        if (mounted) setState(() => _position = position);
      }),
    );
    _subs.add(
      _player.onPlayerComplete.listen((_) {
        if (!mounted) return;
        setState(() {
          _position = Duration.zero;
          _playing = false;
          _started = false;
        });
      }),
    );
    _subs.add(
      _player.onPlayerStateChanged.listen((state) {
        if (mounted) setState(() => _playing = state == PlayerState.playing);
      }),
    );
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      await _player.setSourceUrl(widget.url);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  Future<void> _toggle() async {
    try {
      if (_playing) {
        await _player.pause();
      } else if (!_started) {
        _started = true;
        await _player.play(UrlSource(widget.url));
      } else {
        await _player.resume();
      }
      if (mounted) setState(() => _error = false);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  Future<void> _seek(double value) async {
    try {
      await _player.seek(Duration(milliseconds: value.round()));
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    unawaited(_player.dispose().catchError((_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final maxMs = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds.toDouble()
        : 1.0;
    final posMs = _position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();
    final label = _duration.inMilliseconds > 0
        ? Formatters.duration(_duration)
        : '--:--';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.45,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AudioArtwork(extension: widget.extension),
              Center(
                child: GestureDetector(
                  onTap: _toggle,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: palette.butter,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 38,
                      color: palette.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            IconButton(
              onPressed: _toggle,
              color: palette.ink,
              icon: Icon(
                _playing
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: palette.accent,
                  inactiveTrackColor: palette.line,
                  thumbColor: palette.accent,
                  overlayColor: palette.accent.withValues(alpha: 0.12),
                ),
                child: Slider(
                  value: posMs,
                  max: maxMs,
                  onChanged: _duration.inMilliseconds > 0 ? _seek : null,
                ),
              ),
            ),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: palette.mute),
            ),
          ],
        ),
        if (_error)
          Text(
            l10n.errorNetwork,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: palette.coral),
          ),
      ],
    );
  }
}
