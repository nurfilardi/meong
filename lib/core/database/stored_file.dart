import 'package:meong/core/utils/file_category.dart';
import 'package:meong/core/utils/file_validator.dart';
import 'package:meong/core/utils/url_utils.dart';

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

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'url': url,
      'name': name,
      'fileName': fileName,
      'sizeBytes': sizeBytes,
      'mimeType': mimeType,
      'category': category.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StoredFile.fromJson(Map<String, dynamic> json) {
    final url = json['url'];
    if (url is! String || !UrlUtils.isValidHttpUrl(url)) {
      throw const FormatException('url');
    }

    final rawName = (json['name'] as String?)?.trim();
    final rawFileName = (json['fileName'] as String?)?.trim();
    final fileName = rawFileName == null || rawFileName.isEmpty
        ? UrlUtils.fileNameFromUrl(url)
        : rawFileName;
    final name = rawName == null || rawName.isEmpty
        ? fileName ?? 'file'
        : rawName;
    if (fileName == null || fileName.isEmpty) {
      throw const FormatException('fileName');
    }

    final rawSize = json['sizeBytes'];
    final sizeBytes = rawSize is num ? rawSize.toInt() : 0;
    if (sizeBytes < 0) throw const FormatException('sizeBytes');

    final rawCreatedAt = json['createdAt'];
    final createdAt = rawCreatedAt is String
        ? DateTime.tryParse(rawCreatedAt)
        : null;
    if (createdAt == null) throw const FormatException('createdAt');

    final rawCategory = json['category'] ?? json['kind'];
    final category = _categoryFrom(rawCategory);

    return StoredFile(
      id: 0,
      url: url,
      name: name,
      fileName: fileName,
      sizeBytes: sizeBytes,
      mimeType: json['mimeType'] as String?,
      category: category,
      createdAt: createdAt,
    );
  }

  static FileCategory _categoryFrom(Object? value) {
    for (final category in FileCategory.values) {
      if (category.name == value) return category;
    }
    return FileCategory.other;
  }
}
