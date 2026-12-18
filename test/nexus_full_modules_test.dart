import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kandb_management_nexus/nexus_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every admin feature opens from the complete workspace hub', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const NexusApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('enter-workspace')));
    await tester.pumpAndSettle();

    for (final feature in nexusFeatures) {
      await tester.tap(find.byKey(const ValueKey('nexus-menu-button')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, feature.title);
      await tester.pumpAndSettle();

      final destination = find.byKey(ValueKey('feature-${feature.id}'));
      expect(destination, findsOneWidget, reason: '${feature.title} must appear in the feature hub.');

      await tester.tap(destination);
      await tester.pumpAndSettle();

      expect(find.byKey(ValueKey('feature-${feature.id}')), findsNothing,
          reason: '${feature.title} should close the hub and open its workspace.');
    }

    await tester.binding.setSurfaceSize(null);
  });
}
