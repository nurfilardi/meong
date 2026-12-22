import 'package:dio/dio.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/core/error/failure.dart';

/// Akun catbox hasil login.
class CatboxAccount {
  const CatboxAccount({required this.username, required this.userhash});

  final String username;
  final String userhash;
}

/// Login dan lupa password akun catbox.moe lewat HTTP resmi.
class CatboxAuthClient {
  Dio _newDio() {
    return Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
  }

  Future<CatboxAccount?> login({
    required String username,
    required String password,
  }) async {
    final dio = _newDio();
    try {
      final loginResponse = await dio.post<String>(
        AppConstants.loginUrl,
        data: FormData.fromMap(<String, String>{
          'username': username.trim(),
          'password': password,
          'submit': 'Login',
        }),
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: false,
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final cookie = _cookieHeader(loginResponse.headers['set-cookie']);
      final manage = await dio.get<String>(
        AppConstants.manageAccountUrl,
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: true,
          headers: cookie == null ? null : <String, String>{'cookie': cookie},
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final hash = _extractUserhash(manage.data ?? '');
      if (hash == null) return null;

      var name = username.trim();
      try {
        final home = await dio.get<String>(
          AppConstants.catboxBaseUrl,
          options: Options(
            responseType: ResponseType.plain,
            headers: cookie == null
                ? null
                : <String, String>{'cookie': cookie},
          ),
        );
        final match = RegExp(
          r'Logged in as\s+([^<\s]+)',
          caseSensitive: false,
        ).firstMatch(home.data ?? '');
        final found = match?.group(1)?.trim() ?? '';
        if (found.isNotEmpty) name = found;
      } catch (_) {
        // Nama dari input tetap dipakai jika halaman utama gagal dibaca.
      }
      return CatboxAccount(username: name, userhash: hash);
    } on DioException catch (error) {
      throw _dioFailure(error, FailureCode.loginFailed);
    } catch (_) {
      throw const Failure(FailureCode.unknown);
    } finally {
      dio.close();
    }
  }

  Future<bool> forgotPassword(String email) async {
    final dio = _newDio();
    try {
      final response = await dio.post<String>(
        AppConstants.resetPasswordUrl,
        data: FormData.fromMap(<String, String>{
          'email': email.trim(),
          'submit': 'Reset',
        }),
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: false,
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final body = (response.data ?? '').toLowerCase();
      if (body.contains('no account')) return false;
      final status = response.statusCode ?? 0;
      if (status == 302 || status == 303 || status == 200) return true;
      throw const Failure(FailureCode.server);
    } on DioException catch (error) {
      throw _dioFailure(error, FailureCode.server);
    } catch (_) {
      throw const Failure(FailureCode.unknown);
    } finally {
      dio.close();
    }
  }

  String? _cookieHeader(List<String>? setCookies) {
    if (setCookies == null || setCookies.isEmpty) return null;
    final values = setCookies
        .map((value) => value.split(';').first.trim())
        .where((value) => value.contains('='))
        .toList(growable: false);
    return values.isEmpty ? null : values.join('; ');
  }

  String? _extractUserhash(String html) {
    final match = RegExp(
      r'Your userhash is:\s*</b>\s*([0-9a-zA-Z]+)',
      caseSensitive: false,
    ).firstMatch(html);
    return match?.group(1)?.trim();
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
        if (status >= 500) return const Failure(FailureCode.server);
        return Failure(fallback);
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return const Failure(FailureCode.network);
    }
  }
}
