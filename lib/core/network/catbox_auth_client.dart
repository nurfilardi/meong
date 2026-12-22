import 'package:dio/dio.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/file_validator.dart';
import 'package:meong/core/utils/url_utils.dart';

/// Akun catbox hasil login.
class CatboxAccount {
  const CatboxAccount({
    required this.username,
    required this.userhash,
    required this.sessionCookie,
  });

  final String username;
  final String userhash;
  final String sessionCookie;
}

/// Login, lupa password, dan daftar file akun catbox.moe lewat HTTP resmi.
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
      if (cookie == null) return null;
      final headers = <String, String>{'cookie': cookie};
      final manage = await dio.get<String>(
        AppConstants.manageAccountUrl,
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: true,
          headers: headers,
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
            headers: headers,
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
      return CatboxAccount(
        username: name,
        userhash: hash,
        sessionCookie: cookie,
      );
    } on DioException catch (error) {
      throw _dioFailure(error, FailureCode.loginFailed);
    } catch (_) {
      throw const Failure(FailureCode.unknown);
    } finally {
      dio.close();
    }
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    required String captchaToken,
  }) async {
    final dio = _newDio();
    try {
      final page = await dio.get<String>(
        AppConstants.registerUrl,
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: false,
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final cookie = _cookieHeader(page.headers['set-cookie']);
      final response = await dio.post<String>(
        AppConstants.registerActionUrl,
        data: FormData.fromMap(<String, String>{
          'username': username.trim(),
          'email': email.trim(),
          'password': password,
          'g-recaptcha-response': captchaToken,
          'submit': 'Register',
        }),
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: false,
          headers: cookie == null ? null : <String, String>{'cookie': cookie},
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final status = response.statusCode ?? 0;
      final body = (response.data ?? '').trim().toLowerCase();
      if (status == 302 || status == 303) return;
      if (body == 'success' || body == 'ok' || body.contains('success') ||
          body.contains('registered') || body.contains('created')) {
        return;
      }
      throw const Failure(FailureCode.registerFailed);
    } on Failure {
      rethrow;
    } on DioException catch (error) {
      throw _dioFailure(error, FailureCode.registerFailed);
    } catch (_) {
      throw const Failure(FailureCode.registerFailed);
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

  Future<List<StoredFile>> fetchFiles(String sessionCookie) async {
    final dio = _newDio();
    try {
      final headers = <String, String>{'cookie': sessionCookie};
      final files = <StoredFile>[];
      final seen = <String>{};
      var page = 1;
      var maxPage = 1;
      while (page <= maxPage && page <= 20) {
        final url = page == 1
            ? AppConstants.viewFilesUrl
            : '${AppConstants.viewFilesUrl}?page=$page&sortby=oldest';
        final response = await dio.get<String>(
          url,
          options: Options(
            responseType: ResponseType.plain,
            followRedirects: true,
            headers: headers,
            validateStatus: (status) => status != null && status < 500,
          ),
        );
        final body = response.data ?? '';
        if (_isLoginPage(body)) {
          throw const Failure(FailureCode.sessionExpired);
        }
        final pageNumbers = RegExp(
          r'view\.php\?page=(\d+)',
        ).allMatches(body).map((m) => int.tryParse(m.group(1) ?? '') ?? 1);
        for (final number in pageNumbers) {
          if (number > maxPage) maxPage = number;
        }
        for (final file in _parseFiles(body)) {
          if (seen.add(file.url)) files.add(file);
        }
        if (page >= maxPage) break;
        page++;
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
      return files;
    } on Failure {
      rethrow;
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

  bool _isLoginPage(String html) {
    return html.contains('dologin.php') || html.contains('User Login');
  }

  List<StoredFile> _parseFiles(String html) {
    final result = <StoredFile>[];
    final blocks = RegExp(
      r"""<div[^>]*class=['"]col-1-8['"][^>]*>([\s\S]*?)</div>""",
    ).allMatches(html);
    for (final block in blocks) {
      final content = block.group(1) ?? '';
      final urlMatch =
          RegExp(r"href='(https://files\.catbox\.moe/[^']+)'").firstMatch(
            content,
          ) ??
          RegExp(r'href="(https://files\.catbox\.moe/[^"]+)"').firstMatch(
            content,
          );
      final url = urlMatch?.group(1);
      if (url == null) continue;
      final nameMatch =
          RegExp(r"value='([^']+)'").firstMatch(content) ??
          RegExp(r'value="([^"]+)"').firstMatch(content);
      final fileName =
          nameMatch?.group(1)?.trim() ??
          UrlUtils.fileNameFromUrl(url) ??
          'file';
      if (fileName.isEmpty || FileValidator.isBlocked(fileName)) continue;
      final paragraphs = RegExp(
        r'<p>\s*([^<]*?)\s*</p>',
      ).allMatches(content).map((m) => (m.group(1) ?? '').trim()).toList();
      final createdAt = paragraphs.isNotEmpty
          ? DateTime.tryParse(paragraphs.first.replaceFirst(' ', 'T'))
          : null;
      final sizeBytes = paragraphs.length > 1
          ? _parseSize(paragraphs[1])
          : 0;
      result.add(
        StoredFile(
          id: 0,
          url: url,
          name: fileName,
          fileName: fileName,
          sizeBytes: sizeBytes,
          category: FileValidator.categoryFor(fileName),
          createdAt: createdAt ?? DateTime.now(),
        ),
      );
    }
    return result;
  }

  int _parseSize(String text) {
    final match = RegExp(
      r'([\d.,]+)\s*(B|KB|MB|GB|TB)',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return 0;
    final value = double.tryParse(match.group(1)!.replaceAll(',', '')) ?? 0;
    final unit = match.group(2)!.toUpperCase();
    final multiplier = switch (unit) {
      'KB' => 1024,
      'MB' => 1024 * 1024,
      'GB' => 1024 * 1024 * 1024,
      'TB' => 1024 * 1024 * 1024 * 1024,
      _ => 1,
    };
    return (value * multiplier).round();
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
