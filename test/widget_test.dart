import 'package:flutter_test/flutter_test.dart';
import 'package:pocketcrm/main.dart';

void main() {
  testWidgets('PocketCRM dashboard displays correctly', (tester) async {
    await tester.pumpWidget(const PocketCRMApp());

    expect(find.text('POCKETCRM'), findsOneWidget);
    expect(find.text('Good day!'), findsOneWidget);
    expect(find.text('Business overview'), findsOneWidget);
    expect(find.text('Sales overview'), findsOneWidget);
  });
}