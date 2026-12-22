import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';

/// Gambar jaringan asli dengan rasio intrinsik, loading, dan fallback error.
class RemoteImage extends StatefulWidget {
  const RemoteImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.initialAspectRatio = 0.75,
    this.minAspectRatio = 0.55,
    this.maxAspectRatio = 1.9,
  });

  final String url;
  final BoxFit fit;
  final double initialAspectRatio;
  final double minAspectRatio;
  final double maxAspectRatio;

  @override
  State<RemoteImage> createState() => _RemoteImageState();
}

class _RemoteImageState extends State<RemoteImage> {
  late ImageProvider _provider;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  double? _aspectRatio;
  bool _loaded = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(covariant RemoteImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _stop();
      _start();
    }
  }

  void _start() {
    _loaded = false;
    _error = false;
    _aspectRatio = null;
    _provider = NetworkImage(widget.url);
    try {
      final stream = _provider.resolve(const ImageConfiguration());
      _stream = stream;
      final listener = ImageStreamListener(
        (info, _) {
          if (!mounted) return;
          final ratio = info.image.width / info.image.height;
          final clamped = ratio
              .clamp(widget.minAspectRatio, widget.maxAspectRatio)
              .toDouble();
          setState(() {
            _aspectRatio = clamped;
            _loaded = true;
            _error = false;
          });
        },
        onError: (_, _) {
          if (mounted) {
            setState(() {
              _loaded = false;
              _error = true;
            });
          }
        },
      );
      _listener = listener;
      stream.addListener(listener);
    } catch (_) {
      _error = true;
    }
  }

  void _stop() {
    final listener = _listener;
    if (listener != null) {
      _stream?.removeListener(listener);
    }
    _listener = null;
    _stream = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ratio = _aspectRatio ?? widget.initialAspectRatio;
    return AspectRatio(
      aspectRatio: ratio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!_error)
            Image(
              image: _provider,
              fit: widget.fit,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => _Fallback(palette: palette),
            ),
          if (!_loaded && !_error)
            ColoredBox(
              color: palette.bg,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: palette.accent,
                  ),
                ),
              ),
            ),
          if (_error) _Fallback(palette: palette),
        ],
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: palette.bg,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 34,
          color: palette.mute,
        ),
      ),
    );
  }
}
