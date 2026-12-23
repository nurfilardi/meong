import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/audio/sfx_player.dart';
import 'package:meong/core/utils/greeting.dart';
import 'package:meong/design_system/tokens/motion.dart';
import 'package:meong/features/upload/presentation/widgets/upload_sheet.dart';
import 'package:meong/features/onboarding/presentation/widgets/onboarding_view.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key, this.isReplay = false});

  final bool isReplay;

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage>
    with SingleTickerProviderStateMixin {
  final _boxKey = GlobalKey();
  final _fileKey = GlobalKey();
  late final AnimationController _confetti;

  Timer? _typingTimer;
  Timer? _popTimer;
  Timer? _eatTimer;
  Timer? _finishTimer;

  int _step = 0;
  String _title = '';
  bool _eating = false;
  bool _started = false;
  bool _finished = false;
  String? _fileName;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _confetti = AnimationController(
      vsync: this,
      duration: AppMotion.confetti,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _type(Greeting.forNow(AppLocalizations.of(context)));
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _popTimer?.cancel();
    _eatTimer?.cancel();
    _finishTimer?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  void _type(String text) {
    _typingTimer?.cancel();
    setState(() => _title = '');
    var index = 0;
    _typingTimer = Timer.periodic(AppMotion.typingStep, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      index++;
      setState(() => _title = text.substring(0, index.clamp(0, text.length)));
      if (index >= text.length) timer.cancel();
    });
  }

  void _openMascot() {
    if (_step != 0) return;
    final l10n = AppLocalizations.of(context);
    final sfx = ref.read(sfxPlayerProvider);
    setState(() => _step = 1);
    unawaited(sfx.play(Sfx.open));
    _popTimer?.cancel();
    _popTimer = Timer(AppMotion.sfxPopDelay, () {
      if (mounted) unawaited(sfx.play(Sfx.pop));
    });
    _type(l10n.onboardingMeow);
  }

  Future<void> _feed() async {
    if (_eating || _step != 1) return;
    final file = await showUploadSheet(context, returnOnSuccess: true);
    if (!mounted || file == null) return;
    setState(() {
      _fileName = file.name;
      _step = 2;
      _dragOffset = Offset.zero;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _eat();
    });
  }

  void _eat() {
    if (_eating || _fileName == null) return;
    final l10n = AppLocalizations.of(context);
    final sfx = ref.read(sfxPlayerProvider);
    final box = _boxKey.currentContext?.findRenderObject() as RenderBox?;
    final file = _fileKey.currentContext?.findRenderObject() as RenderBox?;
    var target = _dragOffset;
    if (box != null && file != null && box.hasSize && file.hasSize) {
      final boxCenter = box.localToGlobal(box.size.center(Offset.zero));
      final fileCenter = file.localToGlobal(file.size.center(Offset.zero));
      target = boxCenter - fileCenter;
    }
    setState(() {
      _eating = true;
      _dragOffset = target;
    });
    _eatTimer?.cancel();
    _eatTimer = Timer(AppMotion.eatDelay, () {
      if (!mounted) return;
      unawaited(sfx.play(Sfx.success));
      _confetti.forward(from: 0);
      _type(l10n.onboardingNyam);
    });
    _finishTimer?.cancel();
    _finishTimer = Timer(AppMotion.onboardingFinishDelay, () {
      if (mounted) _finish();
    });
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _typingTimer?.cancel();
    _popTimer?.cancel();
    _eatTimer?.cancel();
    _finishTimer?.cancel();
    unawaited(ref.read(onboardingSeenProvider.notifier).markSeen());
    if (widget.isReplay) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingView(
      boxKey: _boxKey,
      fileKey: _fileKey,
      title: _title,
      step: _step,
      eating: _eating,
      fileName: _fileName,
      dragOffset: _dragOffset,
      confetti: _confetti,
      languageCode: Localizations.localeOf(context).languageCode,
      onLanguageSelected: (code) =>
          ref.read(localeProvider.notifier).setLocale(code),
      onOpenMascot: _openMascot,
      onFeed: () => unawaited(_feed()),
      onSkipUpload: _finish,
    );
  }
}
