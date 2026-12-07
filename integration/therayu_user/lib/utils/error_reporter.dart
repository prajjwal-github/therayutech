import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Central place all uncaught/handled errors flow through. Today it logs;
/// wiring a crash service (Crashlytics/Sentry) means changing only [report].
class ErrorReporter {
  ErrorReporter._();

  static Object? lastError;
  static StackTrace? lastStack;

  static void report(Object error, StackTrace? stack, {String? context}) {
    lastError = error;
    lastStack = stack;
    debugPrint('🛑 [${context ?? 'error'}] $error');
    if (stack != null) debugPrint(stack.toString());
  }

  /// Install global handlers. Call once from main() inside the guarded zone.
  static void install() {
    final defaultOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (kDebugMode) {
        defaultOnError?.call(details);
      }
      report(details.exception, details.stack, context: 'FlutterError');
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack, context: 'PlatformDispatcher');
      return true;
    };

    if (!kDebugMode) {
      ErrorWidget.builder = (FlutterErrorDetails details) {
        report(details.exception, details.stack, context: 'BuildError');
        return const Material(
          color: Colors.white,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, color: Color(0xFF3FA5B1), size: 40),
                  SizedBox(height: 12),
                  Text(
                    'Something went wrong on this screen.\nPlease go back and try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'PoppinsRegular', color: Color(0xFF0A3547)),
                  ),
                ],
              ),
            ),
          ),
        );
      };
    }
  }
}
