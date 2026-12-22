import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:meong/core/config/constants.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Menampilkan hanya widget reCAPTCHA catbox.moe di dalam WebView.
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
              final next = expanded ? 500.0 : 96.0;
              if (next != _height) setState(() => _height = next);
            },
          )
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageFinished: (_) => _inject(),
            ),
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
  var meta=document.querySelector('meta[name="viewport"]');
  if (meta) meta.setAttribute('content','width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no');
  var recaptcha=document.querySelector('.g-recaptcha');
  if (!recaptcha) return;
  if (recaptcha.parentElement !== document.body) document.body.appendChild(recaptcha);
  Array.prototype.forEach.call(document.body.children, function(el){
    if (el !== recaptcha) el.style.display='none';
  });
  document.documentElement.style.cssText='margin:0;padding:0;width:100%;height:100%;background:#$hex!important;overflow:hidden!important;';
  document.body.style.cssText='margin:0;padding:0;width:100vw;height:100vh;background:#$hex!important;overflow:hidden!important;display:flex!important;align-items:center!important;justify-content:center!important;';
  recaptcha.style.cssText='position:static!important;margin:0 auto!important;transform:none!important;visibility:visible!important;display:block!important;';
  if (!document.getElementById('meong-captcha-style')) {
    var style=document.createElement('style');
    style.id='meong-captcha-style';
    style.textContent='.g-recaptcha,.g-recaptcha *{visibility:visible!important;}';
    document.head.appendChild(style);
  }
  var last='';
  var lastMode='';
  if (window.__meongCaptchaTimer) clearInterval(window.__meongCaptchaTimer);
  window.__meongCaptchaTimer=setInterval(function(){
    try {
      var t=(window.grecaptcha && grecaptcha.getResponse && grecaptcha.getResponse()) || (document.querySelector('#g-recaptcha-response')||{}).value || '';
      if (t !== last) { last=t; MeongCaptcha.postMessage(t || ''); }
      var f=document.querySelector('.g-recaptcha iframe');
      var h=f ? f.getBoundingClientRect().height : 0;
      var mode=h>120 ? 'expanded' : 'compact';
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
