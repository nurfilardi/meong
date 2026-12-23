import 'package:file_picker/file_picker.dart';

/// Pemilih file untuk sambutan "beri aku makan".
class OnboardingPicker {
  Future<String?> pickFileName() async {
    final file = await FilePicker.pickFile(type: FileType.any);
    return file?.name;
  }
}
