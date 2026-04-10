import 'package:flutter_test/flutter_test.dart';

import 'package:storj_uplink_example/main.dart';

void main() {
  testWidgets('App renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const StorjExampleApp());
    expect(find.text('Storj File Browser'), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
  });
}
