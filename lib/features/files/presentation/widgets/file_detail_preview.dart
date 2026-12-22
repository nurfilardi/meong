import 'package:material_ui/material_ui.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/design_system/components/other_file_artwork.dart';
import 'package:meong/design_system/components/remote_image.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/features/files/presentation/widgets/file_detail_audio.dart';
import 'package:meong/features/files/presentation/widgets/file_detail_video.dart';
import 'package:meong/features/files/presentation/widgets/file_visual_kind.dart';

/// Preview media asli di bottom sheet detail.
class FileDetailPreview extends StatelessWidget {
  const FileDetailPreview({
    super.key,
    required this.file,
    this.onDuration,
  });

  final StoredFile file;
  final ValueChanged<Duration>? onDuration;

  @override
  Widget build(BuildContext context) {
    final kind = file.category.visualKind;
    final child = switch (kind) {
      FileVisualKind.image => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: RemoteImage(
            url: file.url,
            fit: BoxFit.contain,
            initialAspectRatio: 1,
            minAspectRatio: 0.6,
            maxAspectRatio: 1.9,
            cacheWidth: 1600,
          ),
        ),
      ),
      FileVisualKind.video => FileDetailVideo(
        url: file.url,
        onDuration: onDuration,
      ),
      FileVisualKind.audio => FileDetailAudio(
        url: file.url,
        extension: file.extension,
        onDuration: onDuration,
      ),
      FileVisualKind.other => AspectRatio(
        aspectRatio: 1.6,
        child: OtherFileArtwork(extension: file.extension),
      ),
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: child,
    );
  }
}
