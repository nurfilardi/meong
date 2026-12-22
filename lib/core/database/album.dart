/// Album yang tersimpan di riwayat lokal.
class Album {
  const Album({
    required this.id,
    required this.title,
    required this.description,
    required this.fileNames,
    required this.createdAt,
    this.url,
  });

  final int id;
  final String title;
  final String description;
  final String? url;
  final List<String> fileNames;
  final DateTime createdAt;

  int get fileCount => fileNames.length;
}
