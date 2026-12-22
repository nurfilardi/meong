/// File yang akan dikirim ke catbox lewat multipart.
class CatboxUploadFile {
  const CatboxUploadFile({
    required this.name,
    required this.length,
    required this.openRead,
  });

  final String name;
  final int length;
  final Stream<List<int>> Function() openRead;
}
