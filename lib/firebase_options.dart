import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Firebase is configured for Android only.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyB_a4uLcb234V5txLFJdYXhpsMmPudLSvQ",
    appId: "1:111535977258:android:002bd97b030683e60a6453",
    messagingSenderId: "111535977258",
    projectId: "mezaff-eats",
    storageBucket: "mezaff-eats.firebasestorage.app",
  );
}
