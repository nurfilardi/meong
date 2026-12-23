import 'package:meong/core/utils/file_category.dart';
import 'package:meong/core/utils/file_validator.dart';

/// File yang tersimpan di riwayat lokal.
class StoredFile {
  const StoredFile({
    required this.id,
    required this.url,
    required this.name,
    required this.fileName,
    required this.sizeBytes,
    required this.category,
    required this.createdAt,
    this.mimeType,
  });

  final int id;
  final String url;
  final String name;
  final String fileName;
  final int sizeBytes;
  final FileCategory category;
  final DateTime createdAt;
  final String? mimeType;

  String? get extension {
    return FileValidator.extensionOf(fileName) ??
        FileValidator.extensionOf(name);
  }

  StoredFile copyWith({
    int? id,
    String? url,
    String? name,
    String? fileName,
    int? sizeBytes,
    FileCategory? category,
    DateTime? createdAt,
    String? mimeType,
  }) {
    return StoredFile(
      id: id ?? this.id,
      url: url ?? this.url,
      name: name ?? this.name,
      fileName: fileName ?? this.fileName,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      mimeType: mimeType ?? this.mimeType,
    );
  }
}
