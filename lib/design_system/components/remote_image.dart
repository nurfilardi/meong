import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/motion.dart';

/// Gambar jaringan dengan cache disk/memori, rasio intrinsik, dan fallback.
class RemoteImage extends StatefulWidget {
  const RemoteImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.initialAspectRatio = 0.75,
    this.minAspectRatio = 0.55,
    this.maxAspectRatio = 1.9,
    this.cacheWidth = 1000,
  });

  final String url;
  final BoxFit fit;
  final double initialAspectRatio;
  final double minAspectRatio;
  final double maxAspectRatio;
  final int cacheWidth;

  @override
  State<RemoteImage> createState() => _RemoteImageState();
}

class _RemoteImageState extends State<RemoteImage> {
  static final Map<String, double> _ratioCache = <String, double>{};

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
    _aspectRatio = _ratioCache[widget.url];
    _provider = CachedNetworkImageProvider(
      widget.url,
      maxWidth: widget.cacheWidth,
      maxHeight: widget.cacheWidth,
    );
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
          _ratioCache[widget.url] = clamped;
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
          ColoredBox(color: palette.bg),
          if (!_error)
            AnimatedOpacity(
              opacity: _loaded ? 1 : 0,
              duration: AppMotion.fast,
              curve: AppMotion.standard,
              child: Image(
                image: _provider,
                fit: widget.fit,
                width: double.infinity,
                height: double.infinity,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => _Fallback(palette: palette),
              ),
            ),
          if (!_loaded && !_error)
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
