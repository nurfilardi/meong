import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Menampilkan widget reCAPTCHA catbox.moe saja di dalam WebView.
class CaptchaBox extends StatefulWidget {
  const CaptchaBox({super.key, required this.onToken});

  final ValueChanged<String?> onToken;

  @override
  State<CaptchaBox> createState() => _CaptchaBoxState();
}

class _CaptchaBoxState extends State<CaptchaBox> {
  late final WebViewController _controller;
  double _height = 96;
  Timer? _fallbackTimer;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.transparent)
          ..addJavaScriptChannel(
            'MeongCaptcha',
            onMessageReceived: (message) => widget.onToken(message.message),
          )
          ..addJavaScriptChannel(
            'MeongCaptchaState',
            onMessageReceived: (message) {
              if (!mounted) return;
              final expanded = message.message == 'expanded';
              final next = expanded ? 420.0 : 96.0;
              if (next != _height) setState(() => _height = next);
            },
          )
          ..setNavigationDelegate(
            NavigationDelegate(onPageFinished: (_) => unawaited(_inject())),
          )
          ..loadRequest(Uri.parse(AppConstants.registerUrl));
    _fallbackTimer = Timer(const Duration(seconds: 2), _inject);
  }

  Future<void> _inject() async {
    if (!mounted) return;
    final background = context.palette.bg.toARGB32().toRadixString(16);
    final hex = background.padLeft(8, '0').substring(2);
    try {
      await _controller.runJavaScript('''
(function(){
  if (!document.head || document.getElementById('meong-captcha-style')) return;
  var style=document.createElement('style');
  style.id='meong-captcha-style';
  style.textContent="html,body{background:#$hex!important;margin:0!important;padding:0!important;overflow:hidden!important;height:100%!important;}body *{visibility:hidden!important;}.g-recaptcha,.g-recaptcha *{visibility:visible!important;}.g-recaptcha{position:fixed!important;left:50%!important;top:50%!important;transform:translate(-50%,-50%)!important;z-index:2147483647!important;background:#$hex!important;padding:6px!important;}";
  document.head.appendChild(style);
  var last='';
  var lastMode='';
  if (window.__meongCaptchaTimer) clearInterval(window.__meongCaptchaTimer);
  window.__meongCaptchaTimer=setInterval(function(){
    try {
      var t=(window.grecaptcha && grecaptcha.getResponse && grecaptcha.getResponse()) || (document.querySelector('#g-recaptcha-response')||{}).value || '';
      if (t !== last) { last=t; MeongCaptcha.postMessage(t || ''); }
      var c=document.querySelector('iframe[title^="recaptcha challenge"]');
      var r=c ? c.getBoundingClientRect() : null;
      var expanded=r && r.width>20 && r.height>120;
      var mode=expanded ? 'expanded' : 'compact';
      if (mode !== lastMode) { lastMode=mode; MeongCaptchaState.postMessage(mode); }
    } catch(e) {}
  },400);
})();
''');
    } catch (_) {
      // Halaman belum siap; fallback timer akan mencoba lagi.
    }
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      height: _height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      child: WebViewWidget(controller: _controller),
    );
  }
}
