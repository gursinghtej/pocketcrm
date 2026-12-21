// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:pocketcrm/main.dart';
import 'package:pocketcrm/core/database/app_database.dart';

void main() {
  testWidgets('PocketCRM dashboard displays correctly', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(PocketCRMApp(database: database));

    await tester.pumpAndSettle();

    expect(find.text('POCKETCRM'), findsOneWidget);

    await database.close();
  });

  testWidgets('a lead can be converted to a customer', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    await database
        .into(database.leads)
        .insert(
          LeadsCompanion.insert(
            id: 'lead-1',
            name: 'Asha Patel',
            phone: '5550100',
            business: 'Asha Foods',
            email: 'asha@example.com',
            source: 'Referral',
            status: 'Qualified',
            createdAt: Value(DateTime(2026, 1, 1)),
          ),
        );

    await tester.pumpWidget(PocketCRMApp(database: database));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Leads'));
    await tester.pumpAndSettle();
    expect(find.text('Asha Patel'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Convert to Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Convert'));
    await tester.pumpAndSettle();

    final customers = await database.select(database.customers).get();
    final convertedLead = await (database.select(
      database.leads,
    )..where((table) => table.id.equals('lead-1'))).getSingle();

    expect(customers, hasLength(1));
    expect(customers.single.name, 'Asha Patel');
    expect(convertedLead.status, 'Converted');

    await database.close();
  });

  testWidgets('a follow-up is saved and shown by the Due filter', (
    tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    await database
        .into(database.leads)
        .insert(
          LeadsCompanion.insert(
            id: 'lead-follow-up',
            name: 'Meera Stores',
            phone: '5550199',
            business: 'Meera Stores',
            email: 'meera@example.com',
            source: 'Walk-in',
            status: 'New',
            createdAt: Value(DateTime(2026, 1, 1)),
          ),
        );

    await tester.pumpWidget(PocketCRMApp(database: database));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leads'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Set follow-up date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final followUpNote = find.byKey(const Key('follow-up-note-field'));
    await tester.scrollUntilVisible(
      followUpNote,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.enterText(followUpNote, 'Call to confirm the proposal');
    await tester.tap(find.text('Save lead'));
    await tester.pumpAndSettle();

    final savedLead = await (database.select(
      database.leads,
    )..where((table) => table.id.equals('lead-follow-up'))).getSingle();
    expect(savedLead.followUpDate, isNotNull);
    expect(savedLead.followUpNote, 'Call to confirm the proposal');

    await tester.tap(find.text('Due'));
    await tester.pumpAndSettle();
    expect(find.text('Meera Stores'), findsWidgets);
    expect(
      find.text('Next action: Call to confirm the proposal'),
      findsOneWidget,
    );

    await database.close();
  });

  testWidgets('Home and Follow-ups update when a follow-up changes', (
    tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    await database
        .into(database.leads)
        .insert(
          LeadsCompanion.insert(
            id: 'lead-live-follow-up',
            name: 'Live Follow-up Lead',
            phone: '5550111',
            business: 'Live Business',
            email: 'live@example.com',
            source: 'Website',
            status: 'Qualified',
            createdAt: Value(DateTime(2026, 1, 1)),
          ),
        );

    await tester.pumpWidget(PocketCRMApp(database: database));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('home-due-follow-ups-count')),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );

    await (database.update(
      database.leads,
    )..where((table) => table.id.equals('lead-live-follow-up'))).write(
      LeadsCompanion(
        followUpDate: Value(DateTime.now()),
        followUpNote: const Value('Send the revised quote'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('home-due-follow-ups-count')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.event_note_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Live Follow-up Lead'), findsOneWidget);
    expect(find.text('Send the revised quote'), findsOneWidget);

    await (database.update(
      database.leads,
    )..where((table) => table.id.equals('lead-live-follow-up'))).write(
      const LeadsCompanion(
        followUpDate: Value(null),
        followUpNote: Value(null),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No follow-ups scheduled.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dashboard_outlined));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('home-due-follow-ups-count')),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );

    await database.close();
  });

  testWidgets('Home opens real lead and due follow-up views', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    await database.into(database.leads).insert(
          LeadsCompanion.insert(
            id: 'dashboard-lead',
            name: 'Dashboard Lead',
            phone: '',
            business: '',
            email: '',
            source: 'Website',
            status: 'Qualified',
            followUpDate: Value(DateTime.now()),
            followUpNote: const Value('Review quote'),
            createdAt: Value(DateTime(2026, 1, 1)),
          ),
        );
    await tester.pumpWidget(PocketCRMApp(database: database));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-active-leads-count')));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Lead'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dashboard_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-due-follow-ups-count')));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Lead'), findsOneWidget);
    expect(find.text('Review quote'), findsOneWidget);
    await database.close();
  });
}
