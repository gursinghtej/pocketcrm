
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:pocketcrm/main.dart';
import 'package:pocketcrm/core/database/app_database.dart';

void main() {
  testWidgets('PocketCRM dashboard displays correctly', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      PocketCRMApp(database: database),
    );

    await tester.pumpAndSettle();

    expect(find.text('POCKETCRM'), findsOneWidget);

    await database.close();
  });
}
