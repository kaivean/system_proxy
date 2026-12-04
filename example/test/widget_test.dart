import 'package:flutter_test/flutter_test.dart';
import 'package:system_proxy_example/main.dart';

void main() {
  testWidgets('shows the current system has no proxy', (tester) async {
    await tester.pumpWidget(MyApp(readProxy: () async => null));
    await tester.pumpAndSettle();

    expect(find.text('No system proxy'), findsOneWidget);
  });

  testWidgets('shows a PAC URL instead of a missing host and port', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(readProxy: () async => {'url': 'https://example.com/proxy.pac'}),
    );
    await tester.pumpAndSettle();

    expect(find.text('PAC URL: https://example.com/proxy.pac'), findsOneWidget);
    expect(find.textContaining('null:null'), findsNothing);
  });
}
