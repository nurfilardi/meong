import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/design_system/components/m_nav_bar.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/albums/presentation/pages/albums_page.dart';
import 'package:meong/features/files/presentation/pages/files_page.dart';
import 'package:meong/features/settings/presentation/pages/settings_page.dart';
import 'package:meong/features/upload/presentation/widgets/upload_sheet.dart';

/// Kerangka utama: tiga tab + tombol upload mengambang.
class AppRouter extends ConsumerWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(homeTabProvider);
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: index,
            children: const [FilesPage(), AlbumsPage(), SettingsPage()],
          ),
          Positioned(
            left: AppSpacing.page,
            right: AppSpacing.page,
            bottom: AppSpacing.navBottom,
            child: SafeArea(
              top: false,
              child: MNavBar(
                currentIndex: index,
                onSelect: (value) =>
                    ref.read(homeTabProvider.notifier).select(value),
                onAdd: () => showUploadSheet(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
