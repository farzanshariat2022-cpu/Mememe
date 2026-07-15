// lib/firebase_options.dart
//
// PLACEHOLDER FILE. Do not use these values as-is — they are dummies.
//
// To generate the real version of this file:
//   1. Install the FlutterFire CLI:  dart pub global activate flutterfire_cli
//   2. Install the Firebase CLI:     npm install -g firebase-tools
//   3. Log in:                       firebase login
//   4. From the project root, run:   flutterfire configure
//      - Select (or create) your Firebase project (Spark/free plan is fine).
//      - Select "android" as the platform (add "ios" too if you plan to
//        build for iPhone later).
//   5. This command will OVERWRITE this file automatically with your
//      real project's API keys and app IDs. Do not edit it by hand.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform, defaultTargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Web is not configured. Run `flutterfire configure` and add a web app.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // --- REPLACE ALL VALUES BELOW WITH THE OUTPUT OF `flutterfire configure` ---

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_YOUR_ANDROID_API_KEY',
    appId: 'REPLACE_WITH_YOUR_ANDROID_APP_ID',
    messagingSenderId: 'REPLACE_WITH_YOUR_SENDER_ID',
    projectId: 'REPLACE_WITH_YOUR_PROJECT_ID',
    storageBucket: 'REPLACE_WITH_YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_YOUR_IOS_API_KEY',
    appId: 'REPLACE_WITH_YOUR_IOS_APP_ID',
    messagingSenderId: 'REPLACE_WITH_YOUR_SENDER_ID',
    projectId: 'REPLACE_WITH_YOUR_PROJECT_ID',
    storageBucket: 'REPLACE_WITH_YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.example.theArchitect',
  );
}
