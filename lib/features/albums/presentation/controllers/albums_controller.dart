import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/album.dart';
import 'package:meong/core/database/stored_file.dart';

final albumsProvider = StreamProvider<List<Album>>((ref) {
  return ref.watch(albumsRepositoryProvider).watchAll();
});

/// File riwayat untuk dipilih saat membuat album.
final albumFilesProvider = StreamProvider<List<StoredFile>>((ref) {
  return ref.watch(filesRepositoryProvider).watchAll();
});
