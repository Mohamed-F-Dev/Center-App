import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'injection_container.dart';

/// Opt-in preview: run with
/// `flutter run --dart-define=ENABLE_DEVICE_PREVIEW=true`.
const bool _enableDevicePreview = bool.fromEnvironment('ENABLE_DEVICE_PREVIEW');

Future<void> main() async {
  // Device simulation is development-only and opt-in, so normal debug runs use
  // the standard binding. It must install its binding before the default one.
  if (kDebugMode && _enableDevicePreview) {
    DevicePreview.enable();
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }

  await initializeDateFormatting('ar');
  await _initFirebase();
  await initDependencies();
  DevicePreview.enable();
  runApp(const CenterApp());
}

/// Firebase is initialized from the same Daftar project as the website.
/// Startup stays resilient if the SDK cannot load (for example, offline).
Future<void> _initFirebase() async {
  if (Firebase.apps.isNotEmpty) return;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    debugPrint('Firebase initialization skipped: $error');
  }
}
