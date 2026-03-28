import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_whatsapp_clone/main.dart';

void main() {
  testWidgets('WhatsApp clone shows home and opens a chat', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Areeba Khan'), findsOneWidget);

    await tester.tap(find.text('Areeba Khan'));
    await tester.pumpAndSettle();

    expect(find.text('Message'), findsOneWidget);
    expect(
      find.text('Great. Can you also add unread state handling?'),
      findsOneWidget,
    );
  });
}
