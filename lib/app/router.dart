import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/components/m_nav_bar.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/albums/presentation/pages/albums_page.dart';
import 'package:meong/features/files/presentation/pages/files_page.dart';
import 'package:meong/features/settings/presentation/pages/settings_page.dart';
import 'package:meong/features/upload/presentation/widgets/upload_sheet.dart';

/// Kerangka utama: tiga tab + tombol upload mengambang.
class AppRouter extends StatefulWidget {
  const AppRouter({super.key});

  @override
  State<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<AppRouter> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _index,
            children: const [FilesPage(), AlbumsPage(), SettingsPage()],
          ),
          Positioned(
            left: AppSpacing.page,
            right: AppSpacing.page,
            bottom: AppSpacing.navBottom,
            child: SafeArea(
              top: false,
              child: MNavBar(
                currentIndex: _index,
                onSelect: (index) => setState(() => _index = index),
                onAdd: () => showUploadSheet(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
