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

  static const _userAgent =
      'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_setup());
    _fallbackTimer = Timer(const Duration(seconds: 2), _inject);
  }

  Future<void> _setup() async {
    try {
      await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await _controller.setUserAgent(_userAgent);
      await _controller.setBackgroundColor(Colors.transparent);
      await _controller.addJavaScriptChannel(
        'MeongCaptcha',
        onMessageReceived: (message) => widget.onToken(message.message),
      );
      await _controller.addJavaScriptChannel(
        'MeongCaptchaState',
        onMessageReceived: (message) {
          if (!mounted) return;
          final expanded = message.message == 'expanded';
          final next = expanded ? 500.0 : 96.0;
          if (next != _height) setState(() => _height = next);
        },
      );
      await _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => unawaited(_inject()),
        ),
      );
      await _controller.loadRequest(Uri.parse(AppConstants.registerUrl));
    } catch (_) {
      // WebView gagal disiapkan; biarkan UI tetap ringkas.
    }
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
  if (!document.head) return;
  var style=document.getElementById('meong-captcha-style');
  if (!style) {
    style=document.createElement('style');
    style.id='meong-captcha-style';
    document.head.appendChild(style);
  }
  style.textContent="html,body{background:#$hex!important;margin:0!important;padding:0!important;width:100%!important;height:100%!important;overflow:hidden!important;}body *{visibility:hidden!important;}";
  function patchLayout(){
    var r=document.querySelector('.g-recaptcha');
    if (!r) return;
    var n=r;
    while (n && n !== document.documentElement) {
      n.style.setProperty('visibility','visible','important');
      n=n.parentElement;
    }
    r.style.setProperty('visibility','visible','important');
    r.style.setProperty('position','fixed','important');
    r.style.setProperty('left','50%','important');
    r.style.setProperty('top','50%','important');
    r.style.setProperty('transform','translate(-50%,-50%)','important');
    r.style.setProperty('z-index','2147483647','important');
    r.style.setProperty('display','block','important');
  }
  patchLayout();
  var last='';
  var lastMode='';
  if (window.__meongCaptchaTimer) clearInterval(window.__meongCaptchaTimer);
  window.__meongCaptchaTimer=setInterval(function(){
    try {
      patchLayout();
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
