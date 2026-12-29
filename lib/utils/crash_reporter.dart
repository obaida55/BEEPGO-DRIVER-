import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Sends crashes of the app people use (not the debug one) to Firebase Crashlytics, so they can be fixed without
/// waiting for someone to report them. No name, phone number or booking is attached.
/// Call after Firebase.initializeApp.
Future<void> setupCrashReports() async {
  try {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode);
    if (kDebugMode) return;

    final showError = FlutterError.onError;
    FlutterError.onError = (details) {
      showError?.call(details);
      // silent ones are expected failures, e.g. a picture that didn't load
      if (!details.silent) FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (_) {
    // reports are optional: the app opens without them
  }
}
