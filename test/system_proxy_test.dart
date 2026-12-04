import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:system_proxy/src/proxy_settings.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const channel = MethodChannel('system_proxy');

  void mockSettings(Object? response) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getProxySettings');
      return response;
    });
  }

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('returns the Android manual proxy', () async {
    mockSettings({'host': '127.0.0.1', 'port': '8899'});

    expect(await readProxySettings(TargetPlatform.android), {
      'host': '127.0.0.1',
      'port': '8899',
    });
  });

  test('returns null when Android has no proxy', () async {
    mockSettings(null);

    expect(await readProxySettings(TargetPlatform.android), isNull);
  });

  test('does not return a disabled manual proxy', () async {
    mockSettings({'host': '', 'port': 0});

    expect(await readProxySettings(TargetPlatform.android), isNull);
  });

  test('returns the iOS manual proxy', () async {
    mockSettings({'HTTPEnable': 1, 'HTTPProxy': '127.0.0.1', 'HTTPPort': 8899});

    expect(await readProxySettings(TargetPlatform.iOS), {
      'host': '127.0.0.1',
      'port': '8899',
    });
  });

  test('returns the iOS PAC URL without evaluating it', () async {
    mockSettings({
      'HTTPEnable': 0,
      'ProxyAutoConfigEnable': 1,
      'ProxyAutoConfigURLString': 'https://example.com/proxy.pac',
    });

    expect(await readProxySettings(TargetPlatform.iOS), {
      'url': 'https://example.com/proxy.pac',
    });
  });

  test('returns null when iOS has no enabled proxy', () async {
    mockSettings({
      'HTTPEnable': 0,
      'HTTPProxy': '127.0.0.1',
      'HTTPPort': 8899,
      'ProxyAutoConfigEnable': 0,
    });

    expect(await readProxySettings(TargetPlatform.iOS), isNull);
  });

  test('returns the Windows manual proxy and PAC URL', () async {
    mockSettings({
      'proxy': '127.0.0.1:8899',
      'autoConfigUrl': 'https://example.com/proxy.pac',
      'proxyBypass': 'localhost',
    });

    expect(await readProxySettings(TargetPlatform.windows), {
      'host': '127.0.0.1',
      'port': '8899',
      'url': 'https://example.com/proxy.pac',
    });
  });

  test('returns null for empty Windows settings', () async {
    mockSettings(<String, String>{});

    expect(await readProxySettings(TargetPlatform.windows), isNull);
  });

  test('unsupported platforms do not call the native plugin', () async {
    expect(await readProxySettings(TargetPlatform.linux), isNull);
  });
}
