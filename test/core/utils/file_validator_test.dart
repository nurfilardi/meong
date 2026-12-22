import 'package:flutter_test/flutter_test.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/core/utils/file_category.dart';
import 'package:meong/core/utils/file_validator.dart';

void main() {
  test('menolak ekstensi berbahaya', () {
    expect(FileValidator.isBlocked('virus.EXE'), isTrue);
    expect(FileValidator.isBlocked('setup.scr'), isTrue);
    expect(FileValidator.isBlocked('dokumen.docx'), isTrue);
    expect(FileValidator.isBlocked('foto.jpg'), isFalse);
    expect(FileValidator.isBlocked('tanpa-ekstensi'), isFalse);
  });

  test('memvalidasi ukuran file', () {
    expect(
      FileValidator.validate(fileName: 'a.jpg', sizeBytes: 0)?.code,
      FailureCode.emptyFile,
    );
    expect(
      FileValidator.validate(
        fileName: 'a.jpg',
        sizeBytes: AppConstants.maxUploadBytes + 1,
      )?.code,
      FailureCode.fileTooLarge,
    );
    expect(
      FileValidator.validate(fileName: 'a.jpg', sizeBytes: 1024),
      isNull,
    );
  });

  test('mengelompokkan kategori file', () {
    expect(FileValidator.categoryFor('foto.JPG'), FileCategory.image);
    expect(FileValidator.categoryFor('film.mp4'), FileCategory.video);
    expect(FileValidator.categoryFor('lagu.mp3'), FileCategory.audio);
    expect(FileValidator.categoryFor('arsip.zip'), FileCategory.other);
    expect(FileValidator.isPhoto('foto.jpeg'), isTrue);
    expect(FileValidator.isPhoto('film.mp4'), isFalse);
  });
}
