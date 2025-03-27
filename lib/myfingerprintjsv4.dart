import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;
import 'dart:ui_web' as ui;

import 'lock_completer.dart';

class Myfingerprintjsv4 {
  static const _myfingerprintjsv4_id_1 = "_myfingerprintjsv4_id_1";

  static bool _isInitSuccess = false;

  static final LockCompleter lockCompleter = LockCompleter();

  static Future<void> init() async {
    lockCompleter.lock(
      action: () async {
        try {
          await _loadMyfingerprintjsv4();
          _isInitSuccess = true;
        } catch (e) {
          assert(false, "Myfingerprintjsv4 init failed");
        }
      },
    );
  }

  static Future<String?> visitorId() async {
    String? visitorId;
    await lockCompleter.awaitLock(
      action: () {
        if (_isInitSuccess == false) {
          return;
        }
        final visitorIdOnJs = globalContext['visitorId'];
        print("Myfingerprintjsv4初始化成功:$visitorIdOnJs");
        if (visitorIdOnJs == null) {
          // nothing
        } else {
          visitorId = visitorIdOnJs.toString();
        }
      },
    );
    return visitorId;
  }

  static Future<void> _loadMyfingerprintjsv4() async {
    if (web.document.querySelector("#$_myfingerprintjsv4_id_1") != null) {
      return;
    }
    // 1. 加载外部 index.js
    final Completer<void> scriptLoadCompleter = Completer<void>();

    final jsUrl = './assets/packages/myfingerprintjsv4/assets/js/fingerprintjsv4.min.js';
    print("jsUrl:$jsUrl");

    final web.HTMLScriptElement externalScript =
        web.HTMLScriptElement()
          ..id = _myfingerprintjsv4_id_1
          ..text = '''
window.visitorId = null;
  
// Initialize the agent at application startup.
async function initializeFingerprintJS() {
    try {
        const FingerprintJS = await import('$jsUrl');
        const fp = await FingerprintJS.load();
        
        // const FingerprintJS = await import('https://openfpcdn.io/fingerprintjs/v4');
        // const fp = await FingerprintJS.load();

        // Get the visitor identifier when you need it.
        const result = await fp.get();

        // This is the visitor identifier:
        const visitorId = result.visitorId;
        console.log(visitorId);
        
        window.visitorId = result.visitorId;
    } catch (error) {
        console.error(error);
    }
}

// Call the function to initialize FingerprintJS
initializeFingerprintJS().then(() => window.dispatchEvent(new Event('fpjsReady')));
          '''
          ..async = true;

    // 监听加载完成事件，这里需要指明web.Event类型，不然会编译不过
    web.window.addEventListener(
      'fpjsReady',
      (web.Event event) {
        scriptLoadCompleter.complete();
      }.toJS,
    );

    // 将脚本添加到 DOM
    web.document.body!.append(externalScript);

    await scriptLoadCompleter.future;
  }
}
