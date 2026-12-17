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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign-in opens the local design workspace', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Everything,'), findsOneWidget);
    expect(find.textContaining('DESIGN PREVIEW ONLY'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('enter-workspace')));
    await tester.pumpAndSettle();

    expect(find.text('Let’s move business forward.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Needs your attention'), 220, scrollable: find.byType(Scrollable).first);
    expect(find.text('Needs your attention'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('feature menu exposes business modules and data centre', (tester) async {
    await openWorkspace(tester);
    await tester.tap(find.byKey(const ValueKey('nexus-menu-button')));
    await tester.pumpAndSettle();

    expect(find.text('Your K&B workspace'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Staff & admins'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Staff & admins'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Plans & pricing'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Plans & pricing'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Data centre'), 220, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.text('Data centre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data centre'));
    await tester.pumpAndSettle();

    expect(find.textContaining('One ID.'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('staff role does not see admin-only menu items', (tester) async {
    await openWorkspace(tester, role: 'staff');
    await tester.tap(find.byKey(const ValueKey('nexus-menu-button')));
    await tester.pumpAndSettle();

    expect(find.text('Staff & admins'), findsNothing);
    expect(find.text('Plans & pricing'), findsNothing);
    await tester.scrollUntilVisible(find.text('Attendance & shifts'), 220, scrollable: find.byType(Scrollable).last);
    expect(find.text('Attendance & shifts'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('sign out returns to sign-in', (tester) async {
    await openWorkspace(tester);
    await tester.tap(find.byKey(const ValueKey('nexus-menu-button')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Sign out'), 220, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Everything,'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('appearance toggle responds inside workspace', (tester) async {
    await openWorkspace(tester);
    await tester.tap(find.byTooltip('Switch appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Let’s move business forward.'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('customer search filters directory records', (tester) async {
    await openWorkspace(tester);
    await tester.tap(find.byKey(const ValueKey('nexus-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('feature-customers')));
    await tester.pumpAndSettle();

    expect(find.text('Ravi Patel'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Amit');
    await tester.pumpAndSettle();
    expect(find.text('Amit Prajapati'), findsOneWidget);
    expect(find.text('Ravi Patel'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });
}
