import 'package:material_ui/material_ui.dart';
import 'package:meong/core/database/stored_file.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';

/// Daftar file riwayat dengan checkbox untuk dipilih ke album.
class AlbumFilePicker extends StatelessWidget {
  const AlbumFilePicker({
    super.key,
    required this.files,
    required this.selectedUrls,
    required this.onToggle,
  });

  final List<StoredFile> files;
  final Set<String> selectedUrls;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: 168,
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.line),
      ),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: files.length,
        itemBuilder: (context, index) {
          final file = files[index];
          final selected = selectedUrls.contains(file.url);
          return Material(
            color: Colors.transparent,
            child: CheckboxListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
              ),
              controlAffinity: ListTileControlAffinity.leading,
              value: selected,
              onChanged: (_) => onToggle(file.url),
              title: Text(
                file.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          );
        },
      ),
    );
  }
}
