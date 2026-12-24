
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }

    throw UnsupportedError(
      'Firebase is configured for Android only.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAespSq7MZ63UJNgbEvn9SnKb9S2KJ8sQY',
    appId: '1:274089778083:android:54fdbb376a05e1b9e39816',
    messagingSenderId: '274089778083',
    projectId: 'my-society-c5e79',
    storageBucket: 'my-society-c5e79.firebasestorage.app',
  );
}
