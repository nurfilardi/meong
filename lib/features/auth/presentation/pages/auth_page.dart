import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meong/app/di.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/core/error/failure.dart';
import 'package:meong/design_system/components/cat_box.dart';
import 'package:meong/design_system/components/m_button.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/features/auth/presentation/widgets/auth_field.dart';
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

  _AuthMode _mode = _AuthMode.login;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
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
      ref.invalidate(accountVideosProvider);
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

  Future<void> _openRegister() async {
    final l10n = AppLocalizations.of(context);
    final opened = await ref
        .read(settingsActionsProvider)
        .openLink(AppConstants.registerUrl);
    if (!opened && mounted) {
      setState(() => _error = l10n.aboutOpenFailed);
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
          obscure: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) {
            if (!_busy) _submitLogin();
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.authLoginHint,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.palette.mute),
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
        Text(
          l10n.authForgotTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.authForgotNote,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.palette.mute),
        ),
        const SizedBox(height: AppSpacing.md),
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
        Text(
          l10n.authRegisterTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.authRegisterNote,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.palette.mute),
        ),
        const SizedBox(height: AppSpacing.lg),
        _feedback(l10n),
        const SizedBox(height: AppSpacing.md),
        MButton(
          label: l10n.authOpenRegister,
          icon: Icons.open_in_new_rounded,
          onPressed: _openRegister,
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
                        child: CatBox(
                          opened: true,
                          eyeOffset: Offset.zero,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.authTitle,
                    textAlign: TextAlign.center,
                    style: textTheme.displayMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.authSubtitle,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.mute,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  form,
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
