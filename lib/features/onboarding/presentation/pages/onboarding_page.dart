import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/app/router.dart';
import 'package:meong/core/audio/sfx_player.dart';
import 'package:meong/core/utils/greeting.dart';
import 'package:meong/design_system/tokens/motion.dart';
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
  final _userhashController = TextEditingController();
  final _userhashFocus = FocusNode();
  late final AnimationController _confetti;

  Timer? _typingTimer;
  Timer? _popTimer;
  Timer? _eatTimer;
  Timer? _finishTimer;

  int _step = 0;
  String _title = '';
  bool _opened = false;
  bool _eating = false;
  bool _started = false;
  bool _finished = false;
  Offset _eyeOffset = Offset.zero;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _confetti = AnimationController(
      vsync: this,
      duration: AppMotion.confetti,
    );
    unawaited(_loadUserhash());
  }

  Future<void> _loadUserhash() async {
    try {
      final hash =
          (await ref.read(secureStorageProvider).readUserhash())?.trim() ?? '';
      if (mounted && hash.isNotEmpty && _userhashController.text.isEmpty) {
        _userhashController.text = hash;
      }
    } catch (_) {
      // Abaikan; pengguna tetap bisa mengisi manual.
    }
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
    _userhashController.dispose();
    _userhashFocus.dispose();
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

  void _trackEyes(PointerEvent event) {
    if (_step != 1) return;
    final box = _boxKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final local = box.globalToLocal(event.position);
    final next = Offset(
      ((local.dx - box.size.width / 2) / 30).clamp(-5.0, 5.0),
      ((local.dy - box.size.height * 0.4) / 30).clamp(-4.0, 4.0),
    );
    if ((next - _eyeOffset).distanceSquared < 0.01) return;
    setState(() => _eyeOffset = next);
  }

  void _openBox() {
    if (_step != 0) return;
    final l10n = AppLocalizations.of(context);
    final sfx = ref.read(sfxPlayerProvider);
    setState(() {
      _step = 1;
      _opened = true;
    });
    unawaited(sfx.play(Sfx.open));
    _popTimer?.cancel();
    _popTimer = Timer(AppMotion.sfxPopDelay, () {
      if (mounted) unawaited(sfx.play(Sfx.pop));
    });
    _type(l10n.onboardingMeow);
  }

  Future<void> _feedUserhash() async {
    if (_step != 1) return;
    final l10n = AppLocalizations.of(context);
    final userhash = _userhashController.text.trim();
    _userhashFocus.unfocus();
    if (userhash.isNotEmpty) {
      try {
        await ref.read(secureStorageProvider).writeUserhash(userhash);
        if (mounted) ref.invalidate(userhashProvider);
      } catch (_) {
        // Userhash gagal disimpan: sambutan tetap lanjut.
      }
    }
    if (!mounted) return;
    unawaited(ref.read(sfxPlayerProvider).play(Sfx.swipe));
    _type(l10n.onboardingHi);
    setState(() {
      _step = 2;
      _dragOffset = Offset.zero;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_eating) return;
    setState(() => _dragOffset += details.delta);
  }

  void _onPanEnd(DragEndDetails details) {
    if (_eating) return;
    if (_dragOffset.dy < -60 || _dragOffset.distance < 6) {
      _eat();
    } else {
      setState(() => _dragOffset = Offset.zero);
    }
  }

  void _eat() {
    if (_step != 2 || _eating) return;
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
      if (mounted) unawaited(_finish());
    });
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    _typingTimer?.cancel();
    _popTimer?.cancel();
    _eatTimer?.cancel();
    _finishTimer?.cancel();
    await ref.read(appPreferencesProvider).setOnboardingSeen(true);
    if (!mounted) return;
    if (widget.isReplay) {
      Navigator.of(context).maybePop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const AppRouter()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingView(
      boxKey: _boxKey,
      fileKey: _fileKey,
      title: _title,
      step: _step,
      opened: _opened,
      eating: _eating,
      eyeOffset: _eyeOffset,
      dragOffset: _dragOffset,
      userhashController: _userhashController,
      userhashFocus: _userhashFocus,
      confetti: _confetti,
      onOpenBox: _openBox,
      onTrackEyes: _trackEyes,
      onUserhashSubmitted: () => unawaited(_feedUserhash()),
      onEat: _eat,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
    );
  }
}
