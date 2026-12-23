import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/components/reveal.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/auth/presentation/widgets/auth_field.dart';
import 'package:lottie/lottie.dart';
import 'package:meong/features/auth/presentation/widgets/captcha_box.dart';
import 'package:meong/l10n/generated/app_localizations.dart';

enum _AuthMode { login, forgot, register }

/// Gerbang wajib login ke akun catbox.moe.
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _email = TextEditingController();
  final _passwordFocus = FocusNode();

  _AuthMode _mode = _AuthMode.login;
  bool _busy = false;
  String? _error;
  String? _info;
  String? _captchaToken;
  int _captchaKey = 0;

  @override
  void initState() {
    super.initState();
    _passwordFocus.addListener(_onPasswordFocus);
  }

  void _onPasswordFocus() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _passwordFocus.removeListener(_onPasswordFocus);
    _passwordFocus.dispose();
    _username.dispose();
    _password.dispose();
    _email.dispose();
    super.dispose();
  }

  void _switchMode(_AuthMode mode) {
    setState(() {
      _mode = mode;
      _error = null;
      _info = null;
    });
  }

  Future<void> _submitLogin() async {
    final l10n = AppLocalizations.of(context);
    final username = _username.text.trim();
    final password = _password.text;
    if (username.isEmpty || password.isEmpty) {
      setState(() => _error = l10n.authFillLogin);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .login(username: username, password: password);
      if (!mounted) return;
      ref.invalidate(authSessionProvider);
      ref.invalidate(userhashProvider);
      ref.invalidate(accountFilesProvider);
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failure.message(l10n);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.errorUnknown;
      });
    }
  }

  Future<void> _submitForgot() async {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = l10n.authFillEmail);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await ref.read(authRepositoryProvider).forgotPassword(email);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _info = l10n.authResetSent;
      });
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failure.message(l10n);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.errorUnknown;
      });
    }
  }

  Future<void> _submitRegister() async {
    final l10n = AppLocalizations.of(context);
    final username = _username.text.trim();
    final email = _email.text.trim();
    final password = _password.text;
    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() => _error = l10n.authFillRegister);
      return;
    }
    final token = _captchaToken;
    if (token == null || token.isEmpty) {
      setState(() => _error = l10n.authCaptchaRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .register(
            username: username,
            email: email,
            password: password,
            captchaToken: token,
          );
      if (!mounted) return;
      ref.invalidate(authSessionProvider);
      ref.invalidate(userhashProvider);
      ref.invalidate(accountFilesProvider);
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failure.message(l10n);
        _captchaToken = null;
        _captchaKey++;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.errorUnknown;
        _captchaToken = null;
        _captchaKey++;
      });
    }
  }

  Widget _modeButton(AppLocalizations l10n) {
    final (label, target) = switch (_mode) {
      _AuthMode.login => (l10n.authRegister, _AuthMode.register),
      _AuthMode.forgot => (l10n.authBack, _AuthMode.login),
      _AuthMode.register => (l10n.authLogin, _AuthMode.login),
    };
    return TextButton(
      onPressed: _busy ? null : () => _switchMode(target),
      child: Text(label),
    );
  }

  Widget _feedback(AppLocalizations l10n) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null)
          Text(
            _error!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: palette.coral),
          ),
        if (_info != null)
          Text(
            _info!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: palette.accent),
          ),
      ],
    );
  }

  Widget _loginForm(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthField(
          label: l10n.authUsername,
          controller: _username,
          autofillHints: const [AutofillHints.username],
        ),
        const SizedBox(height: AppSpacing.md),
        AuthField(
          label: l10n.authPassword,
          controller: _password,
          focusNode: _passwordFocus,
          obscure: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) {
            if (!_busy) _submitLogin();
          },
        ),
        const SizedBox(height: AppSpacing.md),
        _feedback(l10n),
        const SizedBox(height: AppSpacing.lg),
        MButton(
          label: _busy ? l10n.authLoggingIn : l10n.authLogin,
          icon: Icons.login_rounded,
          onPressed: _busy ? null : _submitLogin,
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: _busy ? null : () => _switchMode(_AuthMode.forgot),
          child: Text(l10n.authForgot),
        ),
      ],
    );
  }

  Widget _forgotForm(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthField(
          label: l10n.authEmail,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) {
            if (!_busy) _submitForgot();
          },
        ),
        const SizedBox(height: AppSpacing.md),
        _feedback(l10n),
        const SizedBox(height: AppSpacing.lg),
        MButton(
          label: _busy ? l10n.authSendingReset : l10n.authSendReset,
          icon: Icons.lock_reset_rounded,
          onPressed: _busy ? null : _submitForgot,
        ),
      ],
    );
  }

  Widget _registerForm(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthField(
          label: l10n.authUsername,
          controller: _username,
          autofillHints: const [AutofillHints.newUsername],
        ),
        const SizedBox(height: AppSpacing.md),
        AuthField(
          label: l10n.authEmail,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
        ),
        const SizedBox(height: AppSpacing.md),
        AuthField(
          label: l10n.authPassword,
          controller: _password,
          focusNode: _passwordFocus,
          obscure: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
        ),
        const SizedBox(height: AppSpacing.md),
        CaptchaBox(
          key: ValueKey(_captchaKey),
          onToken: (token) {
            if (!mounted) return;
            final next = (token == null || token.isEmpty) ? null : token;
            if (next != _captchaToken) {
              setState(() => _captchaToken = next);
            }
          },
        ),
        const SizedBox(height: AppSpacing.md),
        _feedback(l10n),
        const SizedBox(height: AppSpacing.md),
        MButton(
          label: _busy ? l10n.authRegistering : l10n.authRegister,
          icon: Icons.person_add_alt_1_rounded,
          onPressed: _busy ? null : _submitRegister,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final form = switch (_mode) {
      _AuthMode.login => _loginForm(l10n),
      _AuthMode.forgot => _forgotForm(l10n),
      _AuthMode.register => _registerForm(l10n),
    };
    final (title, subtitle) = switch (_mode) {
      _AuthMode.login => (l10n.authTitle, l10n.authSubtitle),
      _AuthMode.register => (l10n.authRegisterTitle, l10n.authRegisterSubtitle),
      _AuthMode.forgot => (l10n.authForgotTitle, l10n.authForgotSubtitle),
    };
    return Scaffold(
      backgroundColor: palette.bg,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.xl,
                AppSpacing.xxl,
                AppSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: SizedBox(
                      height: 170,
                      child: FittedBox(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Lottie.asset(
                            _passwordFocus.hasFocus
                                ? 'assets/animations/cat_cover.json'
                                : 'assets/animations/cat_box.json',
                            key: ValueKey(_passwordFocus.hasFocus),
                            width: 260,
                            height: 240,
                            repeat: true,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.displayMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.mute,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.04),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(key: ValueKey(_mode), child: form),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: AppSpacing.sm,
            child: SafeArea(child: _modeButton(l10n)),
          ),
        ],
      ),
    );
  }
}
