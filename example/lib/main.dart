import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:system_proxy/system_proxy.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.readProxy = SystemProxy.getProxySettings});

  final Future<Map<String, String>?> Function() readProxy;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _proxyStatus = 'Loading proxy settings…';

  @override
  void initState() {
    super.initState();
    _loadProxySettings();
  }

  Future<void> _loadProxySettings() async {
    String status;
    try {
      final proxy = await widget.readProxy();
      final host = proxy?['host'];
      final port = proxy?['port'];
      final pacUrl = proxy?['url'];
      final details = [
        if (host != null && port != null) 'Manual proxy: $host:$port',
        if (pacUrl != null) 'PAC URL: $pacUrl',
      ];
      status = details.isEmpty ? 'No system proxy' : details.join('\n');
    } on PlatformException {
      status = 'Failed to read system proxy.';
    } on MissingPluginException {
      status = 'The system proxy plugin is not available.';
    }

    if (!mounted) return;
    setState(() => _proxyStatus = status);
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFF202124),
      title: 'System proxy example',
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Center(
          child: Text(
            _proxyStatus,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF202124), fontSize: 16),
          ),
        ),
      ),
    );
  }
}
