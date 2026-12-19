import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kandb_management_nexus/nexus_precision_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('precision workspace opens with the new command dashboard', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusPrecisionApp());
    await tester.pumpAndSettle();

    expect(find.text('Make work'), findsOneWidget);
    expect(find.text('move.'), findsOneWidget);
    await tester.tap(find.text('Enter workspace'));
    await tester.pumpAndSettle();

    expect(find.text('Your business, clearly in view.'), findsOneWidget);
    expect(find.text('NEXUS  /  NETWORK STATUS'), findsOneWidget);
    expect(find.text('Needs your attention'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('admin feature directory exposes the full module catalogue', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusPrecisionApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter workspace'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    expect(find.text('Everything, connected.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Staff & admins'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Staff & admins'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('staff feature directory hides administrator-only tools', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusPrecisionApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Staff member'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter workspace'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    expect(find.text('Staff & admins'), findsNothing);
    expect(find.text('Plans & pricing'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Attendance & shifts'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Attendance & shifts'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });
}
