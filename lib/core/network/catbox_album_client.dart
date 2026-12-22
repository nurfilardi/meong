import 'package:dio/dio.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/file_category.dart';
import 'package:meong/core/utils/file_validator.dart';
import 'package:meong/core/utils/url_utils.dart';

/// Data album publik catbox.moe hasil parsing halaman /c/<id>.
class CatboxAlbum {
  const CatboxAlbum({
    required this.title,
    required this.description,
    required this.createdAt,
    required this.files,
  });

  final String title;
  final String description;
  final DateTime createdAt;
  final List<StoredFile> files;
}

/// Mengambil metadata dan daftar file dari halaman album publik catbox.moe.
class CatboxAlbumClient {
  CatboxAlbumClient(this._dio);

  final Dio _dio;

  Future<CatboxAlbum> fetch(String rawUrl) async {
    final url = rawUrl.trim();
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'catbox.moe' ||
        !uri.path.startsWith('/c/') ||
        uri.path.length <= 3) {
      throw const Failure(FailureCode.invalidUrl);
    }
    try {
      final response = await _dio.get<String>(
        url,
        options: Options(responseType: ResponseType.plain),
      );
      final html = response.data ?? '';
      if (html.trim().isEmpty) {
        throw const Failure(FailureCode.invalidResponse);
      }
      return _parse(html, url);
    } on Failure {
      rethrow;
    } on DioException catch (error) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.transformTimeout:
          throw const Failure(FailureCode.timeout);
        case DioExceptionType.connectionError:
        case DioExceptionType.badCertificate:
          throw const Failure(FailureCode.network);
        case DioExceptionType.badResponse:
          final status = error.response?.statusCode ?? 0;
          if (status == 404) throw const Failure(FailureCode.notFound);
          if (status >= 500) throw const Failure(FailureCode.server);
          throw const Failure(FailureCode.albumFailed);
        case DioExceptionType.cancel:
        case DioExceptionType.unknown:
          throw const Failure(FailureCode.network);
      }
    } catch (_) {
      throw const Failure(FailureCode.albumFailed);
    }
  }

  CatboxAlbum _parse(String html, String albumUrl) {
    final titleMatch = RegExp(
      r'<h1>(.*?)</h1>',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(html);
    final title = _decode(titleMatch?.group(1) ?? '').trim();

    final titleBlock = RegExp(
      r'<div class="title">([\s\S]*?)</div>',
      caseSensitive: false,
    ).firstMatch(html);
    final paragraphs = RegExp(
      r'<p>\s*([^<]*?)\s*</p>',
      caseSensitive: false,
    ).allMatches(titleBlock?.group(1) ?? '').map((m) => _decode(m.group(1) ?? '').trim()).toList();
    var createdAt = DateTime.now();
    var description = '';
    for (final paragraph in paragraphs) {
      if (paragraph.startsWith('Created ')) {
        createdAt = _parseDate(paragraph.substring(8)) ?? createdAt;
      } else if (paragraph.isNotEmpty) {
        description = paragraph;
      }
    }

    final files = <StoredFile>[];
    final seen = <String>{};
    final listBlock = RegExp(
      r'<div class="imagelist"[^>]*>([\s\S]*?)</div>',
      caseSensitive: false,
    ).firstMatch(html);
    final source = listBlock?.group(1) ?? html;
    final linkPattern = RegExp(
      r"""href=['"](https://files\.catbox\.moe/[^'"]+)['"]""",
      caseSensitive: false,
    );
    for (final match in linkPattern.allMatches(source)) {
      final fileUrl = match.group(1);
      if (fileUrl == null || !seen.add(fileUrl)) continue;
      final fileName = UrlUtils.fileNameFromUrl(fileUrl);
      if (fileName == null || fileName.isEmpty) continue;
      if (FileValidator.isBlocked(fileName)) continue;
      files.add(
        StoredFile(
          id: 0,
          url: fileUrl,
          name: fileName,
          fileName: fileName,
          sizeBytes: 0,
          category: FileValidator.categoryFor(fileName),
          createdAt: createdAt,
        ),
      );
    }
    return CatboxAlbum(
      title: title.isEmpty ? 'Album' : title,
      description: description,
      createdAt: createdAt,
      files: files,
    );
  }

  DateTime? _parseDate(String text) {
    final match = RegExp(
      r'([A-Za-z]+)\s+(\d{1,2})\s+(\d{4})',
    ).firstMatch(text.trim());
    if (match == null) return null;
    const months = <String, int>{
      'january': 1,
      'february': 2,
      'march': 3,
      'april': 4,
      'may': 5,
      'june': 6,
      'july': 7,
      'august': 8,
      'september': 9,
      'october': 10,
      'november': 11,
      'december': 12,
    };
    final month = months[match.group(1)!.toLowerCase()];
    final day = int.tryParse(match.group(2) ?? '');
    final year = int.tryParse(match.group(3) ?? '');
    if (month == null || day == null || year == null) return null;
    return DateTime(year, month, day);
  }

  String _decode(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ');
  }
}
