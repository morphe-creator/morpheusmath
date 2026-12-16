// File generated from Firebase project morphetrainning (Android client).
// Re-run if you add iOS/Web apps:
//   dart pub global activate flutterfire_cli
//   flutterfire configure --project=morphetrainning
//
// Until real keys are present, [DefaultFirebaseOptions.isConfigured] is false
// and cloud features stay disabled (local play continues to work).

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  /// True only after real API keys are present for the current platform.
  static bool get isConfigured {
    final key = currentPlatform.apiKey;
    return key.isNotEmpty &&
        key != 'REPLACE_ME' &&
        !key.startsWith('YOUR_');
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        return android;
    }
  }

  // Project: morphetrainning — from google-services.json (Android).
  // Web/iOS app entries are not registered yet; placeholders keep those platforms off.

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:440900790104:web:REPLACE_ME',
    messagingSenderId: '440900790104',
    projectId: 'morphetrainning',
    authDomain: 'morphetrainning.firebaseapp.com',
    storageBucket: 'morphetrainning.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCgDjKwy9m4PbsWc-Mmm_DAFPCMQS1kxj8',
    appId: '1:440900790104:android:3c7670d81fb6c32845e72d',
    messagingSenderId: '440900790104',
    projectId: 'morphetrainning',
    storageBucket: 'morphetrainning.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBeN-kTPanw1WJJliLUxI30hE263bjmfbg',
    appId: '1:440900790104:ios:7441a89a9cf61b1e45e72d',
    messagingSenderId: '440900790104',
    projectId: 'morphetrainning',
    storageBucket: 'morphetrainning.firebasestorage.app',
    iosBundleId: 'com.morpheus-academy.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:440900790104:ios:REPLACE_ME',
    messagingSenderId: '440900790104',
    projectId: 'morphetrainning',
    storageBucket: 'morphetrainning.firebasestorage.app',
    iosBundleId: 'com.morpheus_academy.app',
  );
}
