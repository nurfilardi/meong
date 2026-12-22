import 'package:meong/core/utils/file_category.dart';
import 'package:meong/design_system/components/file_preview.dart';

extension FileCategoryVisual on FileCategory {
  FileVisualKind get visualKind {
    return switch (this) {
      FileCategory.image => FileVisualKind.image,
      FileCategory.video => FileVisualKind.video,
      FileCategory.audio => FileVisualKind.audio,
      FileCategory.other => FileVisualKind.other,
    };
  }
}
