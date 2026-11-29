import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tessera_studio/platform/window_appearance.dart';

/// The Dart half of the Mac's title bar following the Theme setting.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PlatformWindowAppearance.channel, (
          call,
        ) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PlatformWindowAppearance.channel, null);
  });

  test('a Mac is told the theme by name', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    const appearance = PlatformWindowAppearance();
    await appearance.apply(ThemeMode.light);
    await appearance.apply(ThemeMode.dark);
    await appearance.apply(ThemeMode.system);
    expect(
      [for (final c in calls) (c.method, c.arguments)],
      [
        ('setAppearance', 'light'),
        ('setAppearance', 'dark'),
        ('setAppearance', 'system'),
      ],
    );
  });

  test('no other platform is asked', () async {
    for (final platform in TargetPlatform.values) {
      if (platform == TargetPlatform.macOS) continue;
      debugDefaultTargetPlatformOverride = platform;
      await const PlatformWindowAppearance().apply(ThemeMode.dark);
    }
    expect(calls, isEmpty);
  });

  test('a runner without the handler is no error', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PlatformWindowAppearance.channel, null);
    await const PlatformWindowAppearance().apply(ThemeMode.dark);
  });
}
