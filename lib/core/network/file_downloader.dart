import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:meong/core/error/failure.dart';

/// Mengunduh file dari URL lalu menyimpannya lewat file picker Android.
class FileDownloader {
  FileDownloader(this._dio);

  final Dio _dio;

  Future<bool> download({
    required String url,
    required String fileName,
    String? mimeType,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final data = response.data;
      if (data == null || data.isEmpty) {
        throw const Failure(FailureCode.downloadFailed);
      }
      final saved = await FilePicker.saveFile(
        fileName: fileName,
        bytes: Uint8List.fromList(data),
        mimeType: mimeType ?? 'application/octet-stream',
      );
      return saved != null;
    } on Failure {
      rethrow;
    } catch (_) {
      throw const Failure(FailureCode.downloadFailed);
    }
  }
}
