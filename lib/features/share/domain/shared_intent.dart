/// File yang dibagikan dari aplikasi lain.
class SharedFileInput {
  const SharedFileInput({
    required this.path,
    required this.name,
    this.mimeType,
  });

  final String path;
  final String name;
  final String? mimeType;
}

/// Data hasil share Android: file dan/atau teks.
class SharedIntentData {
  const SharedIntentData({
    this.files = const <SharedFileInput>[],
    this.text,
  });

  final List<SharedFileInput> files;
  final String? text;

  bool get hasContent => files.isNotEmpty || (text?.trim().isNotEmpty ?? false);
}
