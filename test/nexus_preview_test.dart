import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kandb_management_nexus/nexus_app.dart';

Future<void> openWorkspace(WidgetTester tester, {String role = 'admin'}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await tester.pumpWidget(const NexusApp());
  await tester.pumpAndSettle();
  if (role == 'staff') {
    await tester.tap(find.text('Staff member'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byKey(const ValueKey('enter-workspace')));
  await tester.pumpAndSettle();
}

Future<void> openFeatureHub(WidgetTester tester) async {
  await tester.tap(find.text('More'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign-in opens the complete local management workspace', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusApp());
    await tester.pumpAndSettle();

    expect(find.text('Your operation,'), findsOneWidget);
    expect(find.text('in sync.'), findsOneWidget);
    expect(find.textContaining('DESIGN PREVIEW ONLY'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('enter-workspace')));
    await tester.pumpAndSettle();

    expect(find.text('Here is your business at a glance.'), findsOneWidget);
    expect(find.text('Business pulse'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('feature hub exposes the complete business module catalogue', (tester) async {
    await openWorkspace(tester);
    await openFeatureHub(tester);

    expect(find.text('Your workspace'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Staff & admins'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Staff & admins'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Plans & pricing'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Plans & pricing'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Data centre'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Data centre'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('staff role cannot access admin-only features', (tester) async {
    await openWorkspace(tester, role: 'staff');
    await openFeatureHub(tester);

    expect(find.text('Staff & admins'), findsNothing);
    expect(find.text('Plans & pricing'), findsNothing);
    await tester.scrollUntilVisible(find.text('Attendance & shifts'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Attendance & shifts'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('sign out returns to the workspace sign-in screen', (tester) async {
    await openWorkspace(tester);
    await openFeatureHub(tester);
    await tester.scrollUntilVisible(find.text('Sign out'), 220, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Your operation,'), findsOneWidget);
    expect(find.text('in sync.'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('appearance control responds inside the workspace', (tester) async {
    await openWorkspace(tester);
    await tester.tap(find.byTooltip('Switch appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Here is your business at a glance.'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('customer search filters sample directory records', (tester) async {
    await openWorkspace(tester);
    await openFeatureHub(tester);
    await tester.tap(find.byKey(const ValueKey('feature-customers')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Kavita Joshi'), 220, scrollable: find.byType(Scrollable).first);
    expect(find.text('Kavita Joshi'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Amit');
    await tester.pumpAndSettle();
    expect(find.text('Kavita Joshi'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });
}
