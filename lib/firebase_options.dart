// Firebase options for ANDROID ONLY project

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are only supported for Android in this project.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCxKaU5WnnFxTbQuITw8zKreDhTSb7bVdk',
    appId: '1:856059462830:android:72fbef70716711fbb7993f',
    messagingSenderId: '856059462830',
    projectId: 'life-line-e6db2',
    storageBucket: 'life-line-e6db2.appspot.com',
  );
}
