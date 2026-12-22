import 'package:flutter_riverpod/flutter_riverpod.dart';

enum FileFilter { all, image, video, other }

final fileFilterProvider = NotifierProvider<FileFilterNotifier, FileFilter>(
  FileFilterNotifier.new,
);

class FileFilterNotifier extends Notifier<FileFilter> {
  @override
  FileFilter build() => FileFilter.all;

  void select(FileFilter filter) {
    state = filter;
  }
}
