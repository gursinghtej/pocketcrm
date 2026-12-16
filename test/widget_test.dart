import 'package:flutter_test/flutter_test.dart';
import 'package:pocketcrm/main.dart';

void main() {
  testWidgets('PocketCRM home page displays correctly', (tester) async {
    await tester.pumpWidget(const PocketCRMApp());

    expect(find.text('PocketCRM'), findsOneWidget);
    expect(
      find.text('Your business relationships, organized.'),
      findsOneWidget,
    );
  });
}