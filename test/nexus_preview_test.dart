// Native redesign smoke tests. All content is local preview data only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kandb_management_nexus/nexus_preview_v2.dart';

Future<void> enterAdmin(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await tester.pumpWidget(const NexusPreviewApp());
  await tester.pump(const Duration(milliseconds: 250));
  await tester.tap(find.text('Enter workspace'));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('sign-in is the first screen and opens admin preview', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusPreviewApp());
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Welcome back.'), findsOneWidget);
    expect(find.text('USER ID'), findsOneWidget);
    expect(find.text('PASSWORD'), findsOneWidget);
    expect(find.textContaining('DESIGN PREVIEW ONLY'), findsOneWidget);

    await tester.tap(find.text('Enter workspace'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('ADMIN WORKSPACE'), findsOneWidget);
    expect(find.text('Your complete business, brought into focus.'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('menu exposes missing business modules and data centre', (tester) async {
    await enterAdmin(tester);
    await tester.tap(find.byKey(const ValueKey('open-nexus-menu')));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Your K&B workspace'), findsOneWidget);
    expect(find.text('Staff & admins'), findsOneWidget);
    expect(find.text('Plans & pricing'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Payments'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Payments'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Data centre'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Data centre'), findsOneWidget);

    await tester.tap(find.text('Data centre'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Connected records.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('BUILT-IN DATA GUARDRAILS'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('BUILT-IN DATA GUARDRAILS'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('staff role hides admin-only data and plan controls', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusPreviewApp());
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Staff member'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Enter workspace'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('STAFF WORKSPACE'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('open-nexus-menu')));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Plans & pricing'), findsNothing);
    expect(find.text('Staff & admins'), findsNothing);
    await tester.scrollUntilVisible(find.text('Attendance & shifts'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Attendance & shifts'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('sign out returns to sign-in preview', (tester) async {
    await enterAdmin(tester);
    await tester.tap(find.byKey(const ValueKey('open-nexus-menu')));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.scrollUntilVisible(find.text('Sign out'), 220, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Sign out'));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Welcome back.'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('appearance control switches theme without leaving workspace', (tester) async {
    await enterAdmin(tester);
    await tester.tap(find.byTooltip('Switch appearance'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('ADMIN WORKSPACE'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });
}
