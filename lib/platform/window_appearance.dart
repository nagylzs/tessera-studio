import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The look of what the system draws around the app: on a Mac the
/// window's title bar and the system's dialogs, which otherwise follow the
/// Mac's appearance whatever the app's Theme setting says (a dark title
/// bar over a light window). Registered in get_it.
abstract interface class WindowAppearance {
  /// Follows [mode]: light, dark, or the system's own.
  Future<void> apply(ThemeMode mode);
}

/// macOS sets the application's `NSAppearance` through the channel that
/// `macos/Runner/MainFlutterWindow.swift` answers; every other platform
/// ignores the call (their title bars are the system's or none).
final class PlatformWindowAppearance implements WindowAppearance {
  const PlatformWindowAppearance();

  static const channel = MethodChannel('eu.nagylzs.tessera_studio/window');

  @override
  Future<void> apply(ThemeMode mode) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS) return;
    try {
      await channel.invokeMethod<void>('setAppearance', mode.name);
    } on PlatformException {
      // cosmetic: the title bar stays the system's
    } on MissingPluginException {
      // a runner without the handler
    }
  }
}
