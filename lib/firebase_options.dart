import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return android;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAWE1IgWJlnQr3R1iMyWCWUb_UfMPLJ8XI',
    appId: '1:45126654090:android:90eb393177a5b7bf35f573',
    messagingSenderId: '45126654090',
    projectId: 'the-architect-97c0b',
    storageBucket: 'the-architect-97c0b.firebasestorage.app',
  );
}

