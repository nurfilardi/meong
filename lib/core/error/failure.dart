import 'package:meong/l10n/generated/app_localizations.dart';

/// Semua kode error Meong.
enum FailureCode {
  network,
  timeout,
  server,
  invalidResponse,
  uploadFailed,
  deleteFailed,
  downloadFailed,
  albumFailed,
  fileTooLarge,
  fileTypeNotAllowed,
  emptyFile,
  fileReadFailed,
  invalidUrl,
  notFound,
  unauthorized,
  loginFailed,
  emailNotFound,
  sessionExpired,
  registerFailed,
  invalidBackup,
  storage,
  unknown,
}

/// Failure yang aman ditampilkan ke pengguna lewat l10n.
class Failure implements Exception {
  const Failure(this.code, {this.detail});

  final FailureCode code;
  final String? detail;

  String message(AppLocalizations l10n) => switch (code) {
    FailureCode.network => l10n.errorNetwork,
    FailureCode.timeout => l10n.errorTimeout,
    FailureCode.server => l10n.errorServer,
    FailureCode.invalidResponse => l10n.errorInvalidResponse,
    FailureCode.uploadFailed => l10n.errorUploadFailed,
    FailureCode.deleteFailed => l10n.errorDeleteFailed,
    FailureCode.downloadFailed => l10n.errorDownloadFailed,
    FailureCode.albumFailed => l10n.errorAlbumFailed,
    FailureCode.fileTooLarge => l10n.errorFileTooLarge,
    FailureCode.fileTypeNotAllowed => l10n.errorFileTypeNotAllowed,
    FailureCode.emptyFile => l10n.errorEmptyFile,
    FailureCode.fileReadFailed => l10n.errorFileReadFailed,
    FailureCode.invalidUrl => l10n.errorInvalidUrl,
    FailureCode.notFound => l10n.errorNotFound,
    FailureCode.unauthorized => l10n.errorUnauthorized,
    FailureCode.loginFailed => l10n.errorLoginFailed,
    FailureCode.emailNotFound => l10n.errorEmailNotFound,
    FailureCode.sessionExpired => l10n.errorSessionExpired,
    FailureCode.registerFailed => l10n.errorRegisterFailed,
    FailureCode.invalidBackup => l10n.errorInvalidBackup,
    FailureCode.storage => l10n.errorStorage,
    FailureCode.unknown => l10n.errorUnknown,
  };

  @override
  String toString() => 'Failure(${code.name})';
}
