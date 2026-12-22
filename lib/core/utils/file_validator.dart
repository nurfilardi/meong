import 'package:meong/core/config/constants.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/file_category.dart';

/// Validasi nama dan ukuran file sebelum upload.
abstract final class FileValidator {
  static const Set<String> imageExtensions = <String>{
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
    'bmp',
    'heic',
    'heif',
    'tif',
    'tiff',
    'svg',
    'avif',
  };

  static const Set<String> photoExtensions = <String>{
    'jpg',
    'jpeg',
    'png',
    'webp',
    'bmp',
    'tif',
    'tiff',
  };

  static const Set<String> videoExtensions = <String>{
    'mp4',
    'mov',
    'mkv',
    'webm',
    'avi',
    'm4v',
    '3gp',
    'mpg',
    'mpeg',
  };

  static const Set<String> audioExtensions = <String>{
    'mp3',
    'wav',
    'm4a',
    'ogg',
    'flac',
    'aac',
    'opus',
    'wma',
  };

  static String? extensionOf(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) return null;
    final extension = fileName.substring(dot + 1).toLowerCase();
    return extension.isEmpty ? null : extension;
  }

  static bool isBlocked(String fileName) {
    final extension = extensionOf(fileName);
    if (extension == null) return false;
    if (AppConstants.blockedExtensions.contains(extension)) return true;
    return AppConstants.blockedExtensionPrefixes.any(
      (prefix) => extension.startsWith(prefix),
    );
  }

  static bool isPhoto(String fileName) {
    final extension = extensionOf(fileName);
    return extension != null && photoExtensions.contains(extension);
  }

  static FileCategory categoryFor(String fileName) {
    final extension = extensionOf(fileName);
    if (extension == null) return FileCategory.other;
    if (imageExtensions.contains(extension)) return FileCategory.image;
    if (videoExtensions.contains(extension)) return FileCategory.video;
    if (audioExtensions.contains(extension)) return FileCategory.audio;
    return FileCategory.other;
  }

  static Failure? validate({required String fileName, required int sizeBytes}) {
    if (sizeBytes <= 0) return const Failure(FailureCode.emptyFile);
    if (sizeBytes > AppConstants.maxUploadBytes) {
      return const Failure(FailureCode.fileTooLarge);
    }
    if (isBlocked(fileName)) {
      return const Failure(FailureCode.fileTypeNotAllowed);
    }
    return null;
  }
}
