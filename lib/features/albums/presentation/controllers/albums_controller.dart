import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/album.dart';

final albumsProvider = StreamProvider<List<Album>>((ref) {
  return ref.watch(albumsRepositoryProvider).watchAll();
});
