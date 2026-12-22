import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/features/share/data/share_intent_source.dart';
import 'package:meong/features/share/domain/shared_intent.dart';
import 'package:meong/features/share/presentation/controllers/shared_upload_controller.dart';
import 'package:meong/features/share/presentation/widgets/shared_upload_sheet.dart';

/// Mendengarkan share Android dan langsung mengunggah isinya.
class ShareIntentListener extends ConsumerStatefulWidget {
  const ShareIntentListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ShareIntentListener> createState() =>
      _ShareIntentListenerState();
}

class _ShareIntentListenerState extends ConsumerState<ShareIntentListener> {
  StreamSubscription<SharedIntentData>? _subscription;
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_listen());
  }

  Future<void> _listen() async {
    const source = ShareIntentSource();
    try {
      _subscription = source.watch().listen(
        _onData,
        onError: (_) {},
      );
    } catch (_) {
      // Plugin tidak tersedia (mis. test): abaikan.
    }
    final initial = await source.initial();
    if (!mounted) return;
    _onData(initial);
  }

  void _onData(SharedIntentData data) {
    if (!mounted || !data.hasContent) return;
    if (ref.read(sharedUploadControllerProvider) is SharedUploadWorking) {
      return;
    }
    unawaited(ref.read(sharedUploadControllerProvider.notifier).handle(data));
    if (_sheetOpen) return;
    _sheetOpen = true;
    showSharedUploadSheet(context).whenComplete(() {
      _sheetOpen = false;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
