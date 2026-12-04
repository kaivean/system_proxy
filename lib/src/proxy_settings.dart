import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;

const _channel = MethodChannel('system_proxy');

/// Reads native settings for the platform selected by the plugin entry point.
Future<Map<String, String>?> readProxySettings(TargetPlatform platform) async {
  switch (platform) {
    case TargetPlatform.android:
      final settings = await _readSettings();
      return settings == null
          ? null
          : _manualProxy(settings['host'], settings['port']);
    case TargetPlatform.iOS:
      final settings = await _readSettings();
      if (settings == null) return null;
      if (settings['HTTPEnable'] == 1) {
        return _manualProxy(settings['HTTPProxy'], settings['HTTPPort']);
      }
      if (settings['ProxyAutoConfigEnable'] == 1) {
        final url = settings['ProxyAutoConfigURLString']?.toString();
        if (url != null && url.isNotEmpty) return {'url': url};
      }
      return null;
    case TargetPlatform.windows:
      final settings = await _readSettings();
      if (settings == null) return null;
      final result = <String, String>{};
      final url = settings['autoConfigUrl']?.toString();
      if (url != null && url.isNotEmpty) result['url'] = url;
      final proxy = settings['proxy']?.toString();
      if (proxy != null && proxy.isNotEmpty) {
        // The WinHTTP string can contain other formats. Only a single
        // host:port is handled here, not per-scheme rules or proxy bypasses.
        final parts = proxy.split(':');
        if (parts.length == 2 && !parts.first.contains('=')) {
          final manualProxy = _manualProxy(parts.first, parts.last);
          if (manualProxy != null) result.addAll(manualProxy);
        }
      }
      return result.isEmpty ? null : result;
    case TargetPlatform.fuchsia:
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
      return null;
  }
}

Future<Map<Object?, Object?>?> _readSettings() =>
    _channel.invokeMapMethod<Object?, Object?>('getProxySettings');

Map<String, String>? _manualProxy(Object? host, Object? port) {
  final address = host?.toString();
  final portString = port?.toString();
  final portNumber = portString == null ? null : int.tryParse(portString);
  if (address == null ||
      address.isEmpty ||
      portNumber == null ||
      portNumber < 1 ||
      portNumber > 65535) {
    return null;
  }
  return {'host': address, 'port': portNumber.toString()};
}
