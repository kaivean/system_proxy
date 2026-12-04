# system_proxy

Read the OS proxy settings from a Flutter app. Use this when requests made through
Dart's `HttpClient` should use a device's manual proxy, for example when debugging
your own app. The plugin returns settings; it does not change the OS proxy or
automatically reroute requests.

读取系统代理配置，可用于让 Flutter 应用的 Dart 网络请求走手动代理。插件只读取配置，不会修改系统设置或自动接管请求。

## Install

    flutter pub add system_proxy

## Platforms

- **Android:** Android 7.0 (API 24) or later.
- **iOS:** Swift Package Manager and CocoaPods. The plugin's deployment target is
  iOS 13; your Flutter SDK may require a newer iOS version.
- **Windows:** manual proxy and automatic configuration URL.
- **macOS, Linux, Web:** not supported.

Starting with `0.2.0`, the minimum SDKs are Flutter 3.41 and Dart 3.11.

## Read the proxy

```dart
import 'package:flutter/widgets.dart';
import 'package:system_proxy/system_proxy.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SystemProxy.getProxySettings();
  // Manual: {'host': '192.168.1.10', 'port': '8888'}
  // Automatic (iOS/Windows): {'url': 'https://example.com/proxy.pac'}
  // Not configured: null
  debugPrint('$settings');
}
```

The plugin does not evaluate PAC scripts or apply proxy bypass rules. It does not
currently parse Windows per-scheme or IPv6 proxy strings.

## Use a manual proxy for one HTTP client

Set this up after Flutter's binding is initialized. This preserves Dart's
default proxy handling when no usable manual proxy is configured.

```dart
import 'dart:io';

import 'package:system_proxy/system_proxy.dart';

Future<HttpClient> createClient() async {
  final client = HttpClient();
  final settings = await SystemProxy.getProxySettings();
  final host = settings?['host'];
  final port = int.tryParse(settings?['port'] ?? '');

  if (host != null &&
      host.isNotEmpty &&
      host != 'null' &&
      port != null &&
      port > 0 &&
      port <= 65535) {
    final address = Uri(host: host, port: port).authority;
    client.findProxy = (_) => 'PROXY ${address}';
  }

  return client;
}
```

Close the client when finished. HTTPS certificate validation still applies.

## Release checks

Run `flutter pub get`, `flutter analyze`, and `flutter test` from the repository
root. Verify a clean host app can build with this package before publishing.
On each supported platform, check that an unset proxy returns `null`, that manual
settings return the expected address, and that a request configured as above
arrives at your test proxy. On iOS, check both SwiftPM and CocoaPods. Then run
`flutter pub publish --dry-run` from the root and review the files and warnings
before running `flutter pub publish`.
