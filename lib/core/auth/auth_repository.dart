import 'package:meong/core/auth/auth_session.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/network/catbox_auth_client.dart';
import 'package:meong/core/storage/app_preferences.dart';
import 'package:meong/core/storage/secure_storage.dart';

/// Menyimpan sesi catbox: userhash di secure storage, username di preferensi.
class AuthRepository {
  AuthRepository(this._client, this._storage, this._preferences);

  final CatboxAuthClient _client;
  final SecureStorage _storage;
  final AppPreferences _preferences;

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final account = await _client.login(username: username, password: password);
    if (account == null) {
      throw const Failure(FailureCode.loginFailed);
    }
    try {
      await _storage.writeUserhash(account.userhash);
      await _storage.writeCatboxSession(account.sessionCookie);
      await _preferences.setCatboxUsername(account.username);
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
    return AuthSession(username: account.username);
  }

  Future<AuthSession> register({
    required String username,
    required String email,
    required String password,
    required String captchaToken,
  }) async {
    await _client.register(
      username: username,
      email: email,
      password: password,
      captchaToken: captchaToken,
    );
    return login(username: username, password: password);
  }

  Future<void> forgotPassword(String email) async {
    final sent = await _client.forgotPassword(email);
    if (!sent) throw const Failure(FailureCode.emailNotFound);
  }

  Future<AuthSession?> restore() async {
    try {
      final hash = (await _storage.readUserhash())?.trim() ?? '';
      final cookie = (await _storage.readCatboxSession())?.trim() ?? '';
      final username = (await _preferences.catboxUsername()).trim();
      if (hash.isEmpty || cookie.isEmpty || username.isEmpty) return null;
      return AuthSession(username: username);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _storage.clearUserhash();
      await _storage.clearCatboxSession();
      await _preferences.setCatboxUsername('');
    } catch (_) {
      throw const Failure(FailureCode.storage);
    }
  }
}
