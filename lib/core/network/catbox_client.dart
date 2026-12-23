import 'package:dio/dio.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/network/catbox_upload_file.dart';
import 'package:meong/core/utils/url_utils.dart';

/// Semua panggilan API catbox.moe.
class CatboxClient {
  CatboxClient(this._dio);

  final Dio _dio;

  Future<String> uploadFile({
    required CatboxUploadFile file,
    String? userhash,
    void Function(double progress)? onProgress,
  }) async {
    final form = FormData();
    form.fields.add(const MapEntry('reqtype', 'fileupload'));
    _addUserhash(form, userhash);
    form.files.add(
      MapEntry(
        'fileToUpload',
        MultipartFile.fromStream(
          file.openRead,
          file.length,
          filename: file.name,
        ),
      ),
    );

    final body = await _post(
      form,
      onSendProgress: onProgress == null
          ? null
          : (sent, total) {
              if (total > 0) onProgress(sent / total);
            },
      fallback: FailureCode.uploadFailed,
    );
    return _expectUrl(body, FailureCode.uploadFailed);
  }

  Future<String> uploadUrl({
    required String url,
    String? userhash,
  }) async {
    final form = FormData();
    form.fields.add(const MapEntry('reqtype', 'urlupload'));
    form.fields.add(MapEntry('url', url.trim()));
    _addUserhash(form, userhash);

    final body = await _post(form, fallback: FailureCode.uploadFailed);
    return _expectUrl(body, FailureCode.uploadFailed);
  }

  Future<void> deleteFiles({
    required String userhash,
    required List<String> fileNames,
  }) async {
    if (userhash.trim().isEmpty) {
      throw const Failure(FailureCode.unauthorized);
    }
    if (fileNames.isEmpty) return;

    final form = FormData();
    form.fields.add(const MapEntry('reqtype', 'deletefiles'));
    form.fields.add(MapEntry('userhash', userhash.trim()));
    form.fields.add(MapEntry('files', fileNames.join(' ')));

    final body = await _post(form, fallback: FailureCode.deleteFailed);
    final lower = body.toLowerCase();
    if (lower != 'ok' && !lower.contains('successfully deleted')) {
      throw Failure(_bodyFailure(body, FailureCode.deleteFailed));
    }
  }

  Future<void> deleteAlbum({
    required String userhash,
    required String short,
  }) async {
    if (userhash.trim().isEmpty) {
      throw const Failure(FailureCode.unauthorized);
    }
    if (short.trim().isEmpty) {
      throw const Failure(FailureCode.albumFailed);
    }

    final form = FormData();
    form.fields.add(const MapEntry('reqtype', 'deletealbum'));
    form.fields.add(MapEntry('userhash', userhash.trim()));
    form.fields.add(MapEntry('short', short.trim()));

    try {
      await _dio.post<String>(
        AppConstants.apiUrl,
        data: form,
        options: Options(responseType: ResponseType.plain),
      );
    } on DioException catch (error) {
      throw _dioFailure(error, FailureCode.albumFailed);
    }
  }

  Future<String> createAlbum({
    required String userhash,
    required String title,
    required String description,
    required List<String> fileNames,
  }) async {
    if (userhash.trim().isEmpty) {
      throw const Failure(FailureCode.unauthorized);
    }
    if (fileNames.isEmpty) {
      throw const Failure(FailureCode.albumFailed);
    }

    final form = FormData();
    form.fields.add(const MapEntry('reqtype', 'createalbum'));
    form.fields.add(MapEntry('userhash', userhash.trim()));
    form.fields.add(MapEntry('title', title.trim()));
    form.fields.add(MapEntry('desc', description.trim()));
    form.fields.add(MapEntry('files', fileNames.join(' ')));

    final body = await _post(form, fallback: FailureCode.albumFailed);
    return _expectUrl(body, FailureCode.albumFailed);
  }

  Future<String> _post(
    FormData form, {
    ProgressCallback? onSendProgress,
    required FailureCode fallback,
  }) async {
    try {
      final response = await _dio.post<String>(
        AppConstants.apiUrl,
        data: form,
        options: Options(responseType: ResponseType.plain),
        onSendProgress: onSendProgress,
      );
      final body = response.data?.trim() ?? '';
      if (body.isEmpty) {
        throw const Failure(FailureCode.invalidResponse);
      }
      return body;
    } on DioException catch (error) {
      throw _dioFailure(error, fallback);
    }
  }

  String _expectUrl(String body, FailureCode fallback) {
    if (UrlUtils.isHttpsUrl(body)) return body;
    throw Failure(_bodyFailure(body, fallback));
  }

  FailureCode _bodyFailure(String body, FailureCode fallback) {
    return _bodyFailureOrNull(body) ?? fallback;
  }

  FailureCode? _bodyFailureOrNull(String body) {
    final text = body.toLowerCase();
    if (text.contains('too large') || text.contains('size')) {
      return FailureCode.fileTooLarge;
    }
    if (text.contains('not allowed') || text.contains('filetype')) {
      return FailureCode.fileTypeNotAllowed;
    }
    if (text.contains("didn't belong") || text.contains('not belong')) {
      return FailureCode.deleteFailed;
    }
    if (text.contains('userhash') ||
        text.contains('hash') ||
        text.contains('not signed in') ||
        text.contains("doesn't have a user") ||
        text.contains('invalid user')) {
      return FailureCode.unauthorized;
    }
    if (text.contains('not found') || text.contains('404')) {
      return FailureCode.notFound;
    }
    return null;
  }

  Failure _dioFailure(DioException error, FailureCode fallback) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const Failure(FailureCode.timeout);
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
        return const Failure(FailureCode.network);
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode ?? 0;
        if (status == 401 || status == 403) {
          return const Failure(FailureCode.unauthorized);
        }
        if (status == 404) {
          return const Failure(FailureCode.notFound);
        }
        final data = error.response?.data;
        final body = data is String ? data : '';
        final mapped = _bodyFailureOrNull(body);
        if (mapped != null) return Failure(mapped);
        if (body.trim().toLowerCase().startsWith('error')) {
          return Failure(fallback);
        }
        if (status >= 500) return const Failure(FailureCode.server);
        return Failure(fallback);
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return const Failure(FailureCode.network);
    }
  }

  void _addUserhash(FormData form, String? userhash) {
    final value = userhash?.trim() ?? '';
    if (value.isNotEmpty) {
      form.fields.add(MapEntry('userhash', value));
    }
  }
}
