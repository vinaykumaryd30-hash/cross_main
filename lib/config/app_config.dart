import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Central place for app-wide configuration.
///
/// IMPORTANT (read this first):
/// The Go backend (see /backend in the project root) runs at
/// http://localhost:8080/api on your computer. A phone or emulator is a
/// *separate device* from your laptop,
/// so "localhost" inside the emulator means the emulator itself, not your
/// laptop. That's why we pick the right host below automatically:
///
///  - Android emulator -> 10.0.2.2 is the special alias Google Android
///    emulator uses to reach your computer's localhost.
///  - iOS simulator / desktop / web -> localhost works directly.
///  - A REAL physical phone (plugged in or on Wi-Fi) -> localhost/10.0.2.2
///    will NOT work. Replace baseUrl below with your computer's LAN IP,
///    e.g. http://192.168.1.15:8080/api (run `ipconfig` / `ifconfig` to
///    find it), and make sure the phone is on the same Wi-Fi network.
class AppConfig {
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:8083/api';
    try {
      if (Platform.isAndroid) return 'http://10.31.240.1:8083/api';
    } catch (_) {
      // Platform isn't available on web, ignore.
    }
    return 'http://localhost:8083/api';
  }

  // Flip this to true temporarily if you want verbose request/response logs
  // printed to the "Run" console in Android Studio while you debug.
  static const bool debugLogging = true;
}
