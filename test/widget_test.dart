import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kandb_management_nexus/theme/nexus_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  test('light theme uses the native Nexus visual system', () {
    expect(NexusTheme.light.useMaterial3, isTrue);
    expect(NexusTheme.light.colorScheme.primary, NexusTheme.violet);
    expect(NexusTheme.light.scaffoldBackgroundColor, isNot(Colors.green));
  });

  test('dark theme is a separate dark palette', () {
    expect(NexusTheme.dark.brightness, Brightness.dark);
    expect(NexusTheme.dark.scaffoldBackgroundColor, isNot(NexusTheme.light.scaffoldBackgroundColor));
  });

  test('appearance control switches between light and dark', () {
    NexusTheme.mode.value = ThemeMode.light;
    NexusTheme.toggleMode();
    expect(NexusTheme.mode.value, ThemeMode.dark);
    NexusTheme.toggleMode();
    expect(NexusTheme.mode.value, ThemeMode.light);
    NexusTheme.mode.value = ThemeMode.system;
  });
}
