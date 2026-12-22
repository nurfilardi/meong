import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/database/stored_file.dart';

final filesHistoryProvider = StreamProvider<List<StoredFile>>((ref) {
  return ref.watch(filesRepositoryProvider).watchAll();
});
