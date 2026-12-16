// Design-only preview smoke tests: UI data is local and isolated from live services.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kandb_management_nexus/nexus_preview.dart';

void main() {
  testWidgets('overview renders with native Nexus navigation', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusPreviewApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('K&B NEXUS'), findsOneWidget);
    expect(find.text('Service pulse'), findsOneWidget);
    expect(find.text('Nexus AI'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('customer search and status filters are interactive', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusPreviewApp());
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey('nav-customers')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('People first.'), findsOneWidget);
    expect(find.text('Ravi Patel'), findsOneWidget);

    await tester.tap(find.text('Due'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Amit Prajapati'), findsOneWidget);
    expect(find.text('Ravi Patel'), findsNothing);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('workspace role can switch to staff preview', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusPreviewApp());
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey('role-preview-toggle')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('STAFF VIEW'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('role-preview-toggle')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('ADMIN VIEW'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });
}
