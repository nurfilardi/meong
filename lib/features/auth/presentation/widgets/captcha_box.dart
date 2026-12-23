import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:meong/design_system/tokens/colors.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Menampilkan widget reCAPTCHA catbox.moe saja lewat halaman HTML minimal.
class CaptchaBox extends StatefulWidget {
  const CaptchaBox({super.key, required this.onToken});

  final ValueChanged<String?> onToken;

  @override
  State<CaptchaBox> createState() => _CaptchaBoxState();
}

class _CaptchaBoxState extends State<CaptchaBox> {
  static const _siteKey = '6LehIwUTAAAAADa6wPZOdkt3YKRCXX4BlvfDaHVo';
  static const _userAgent =
      'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36';

  late final WebViewController _controller;
  double _height = 96;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_setup());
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
          final next = expanded ? 420.0 : 96.0;
          if (next != _height) setState(() => _height = next);
        },
      );
      await _controller.loadHtmlString(_html(), baseUrl: 'https://catbox.moe/user/register.php');
    } catch (_) {
      // WebView gagal disiapkan; biarkan UI tetap ringkas.
    }
  }

  String _html() {
    final palette = context.palette;
    final bg = palette.bg.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
    return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
<style>
html,body{margin:0;padding:0;width:100%;height:100%;overflow:hidden;background:#$bg;display:flex;align-items:center;justify-content:center;}
.g-recaptcha{transform:scale(0.94);transform-origin:center;}
</style>
<script src="https://www.google.com/recaptcha/api.js" async defer></script>
</head>
<body>
<div class="g-recaptcha" data-sitekey="$_siteKey" data-callback="meongToken" data-expired-callback="meongExpired"></div>
<script>
function meongToken(t){ try { MeongCaptcha.postMessage(t || ''); } catch(e) {} }
function meongExpired(){ try { MeongCaptcha.postMessage(''); } catch(e) {} }
var last='';
var lastMode='';
setInterval(function(){
  try {
    var t=(window.grecaptcha && grecaptcha.getResponse && grecaptcha.getResponse()) || (document.querySelector('#g-recaptcha-response')||{}).value || '';
    if (t !== last) { last=t; MeongCaptcha.postMessage(t || ''); }
    var c=document.querySelector('iframe[title^="recaptcha challenge"]');
    var r=c ? c.getBoundingClientRect() : null;
    var visible=r && r.width>20 && r.height>120;
    var mode=visible ? 'expanded' : 'compact';
    if (mode !== lastMode) { lastMode=mode; MeongCaptchaState.postMessage(mode); }
  } catch(e) {}
},350);
</script>
</body>
</html>
''';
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
