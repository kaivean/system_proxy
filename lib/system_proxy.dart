import 'dart:io';

import 'package:flutter/foundation.dart';

import 'src/proxy_settings.dart';

class SystemProxy {
  /// Reads the current system proxy configuration.
  ///
  /// Returns `host` and `port` for a manual proxy, `url` for an automatic
  /// proxy (iOS and Windows), or null if no supported proxy is configured.
  ///
  /// This method neither applies a proxy to network requests nor evaluates PAC
  /// scripts.
  static Future<Map<String, String>?> getProxySettings() async {
    if (kIsWeb) return null;

    if (Platform.isAndroid) {
      return readProxySettings(TargetPlatform.android);
    }
    if (Platform.isIOS) {
      return readProxySettings(TargetPlatform.iOS);
    }
    if (Platform.isWindows) {
      return readProxySettings(TargetPlatform.windows);
    }
    return null;
  }
}
