import 'package:flutter/foundation.dart';

class AppLogger {
  static void d(String message) {
    if (kDebugMode) debugPrint('[D] $message');
  }

  static void e(String message, [Object? error, StackTrace? st]) {
    debugPrint('[E] $message');
    if (error != null) debugPrint('    $error');
    if (st != null) debugPrint('    $st');
  }
}
