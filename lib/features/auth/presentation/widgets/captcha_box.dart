import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:meong/design_system/tokens/radius.dart';
import 'package:meong/design_system/tokens/spacing.dart';
import 'package:meong/l10n/generated/app_localizations.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Tombol verifikasi; reCAPTCHA catbox.moe dibuka di popup.
class CaptchaBox extends StatefulWidget {
  const CaptchaBox({super.key, required this.onToken});

  final ValueChanged<String?> onToken;

  @override
  State<CaptchaBox> createState() => _CaptchaBoxState();
}

class _CaptchaBoxState extends State<CaptchaBox> {
  bool _verified = false;
  Timer? _expiry;

  Future<void> _open() async {
    FocusScope.of(context).unfocus();
    final token = await showDialog<String>(
      context: context,
      builder: (_) => const _CaptchaDialog(),
    );
    if (!mounted || token == null || token.isEmpty) return;
    setState(() => _verified = true);
    widget.onToken(token);
    _expiry?.cancel();
    _expiry = Timer(const Duration(seconds: 110), () {
      if (!mounted) return;
      setState(() => _verified = false);
      widget.onToken(null);
    });
  }

  @override
  void dispose() {
    _expiry?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return OutlinedButton.icon(
      onPressed: _verified ? null : _open,
      icon: Icon(
        _verified ? Icons.check_circle_rounded : Icons.shield_outlined,
        color: palette.accent,
      ),
      label: Text(_verified ? l10n.captchaVerified : l10n.captchaVerify),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: palette.ink,
        backgroundColor: palette.card,
        side: BorderSide(color: palette.line),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }
}

class _CaptchaDialog extends StatefulWidget {
  const _CaptchaDialog();

  @override
  State<_CaptchaDialog> createState() => _CaptchaDialogState();
}

class _CaptchaDialogState extends State<_CaptchaDialog> {
  static const _siteKey = '6LehIwUTAAAAADa6wPZOdkt3YKRCXX4BlvfDaHVo';

  WebViewController? _controller;
  bool _closed = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final background = context.palette.card.toARGB32().toRadixString(16);
    final hex = background.padLeft(8, '0').substring(2);
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..addJavaScriptChannel(
            'MeongCaptcha',
            onMessageReceived: (message) {
              if (!mounted || _closed) return;
              _closed = true;
              Navigator.of(context).pop(message.message);
            },
          )
          ..loadHtmlString(_html(hex), baseUrl: AppConstants.registerUrl);
  }

  String _html(String hex) {
    return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
html,body{margin:0;height:100%;background:#$hex;}
body{display:flex;align-items:center;justify-content:center;overflow:hidden;}
.g-recaptcha{transform:scale(0.85);transform-origin:center;}
</style>
<script src="https://www.google.com/recaptcha/api.js" async defer></script>
</head>
<body>
<div class="g-recaptcha" data-sitekey="$_siteKey" data-callback="done"></div>
<script>function done(t){ MeongCaptcha.postMessage(t); }</script>
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final controller = _controller;
    final height = math.min(600.0, MediaQuery.sizeOf(context).height * 0.8);
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      backgroundColor: palette.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: SizedBox(
        width: 400,
        height: height,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: l10n.uploadCancel,
                icon: Icon(Icons.close_rounded, color: palette.ink),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: controller == null
                  ? const SizedBox.shrink()
                  : WebViewWidget(controller: controller),
            ),
          ],
        ),
      ),
    );
  }
}
