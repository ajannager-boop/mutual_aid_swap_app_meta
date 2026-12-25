import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase options for project paylas-yardimlasma.
/// Android is configured through google-services.json in android/app/;
/// web uses the registered Paylaş Web app configuration below.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return web;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD96-KKaLmYcIH9A0gyXJnf6JQEanMd2eQ',
    appId: '1:45991107741:android:17f124e6b955aa62e24874',
    messagingSenderId: '45991107741',
    projectId: 'paylas-yardimlasma',
    storageBucket: 'paylas-yardimlasma.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB-hhl8pbWq5ZtNYF0wj5JnoTYoaZVci38',
    authDomain: 'paylas-yardimlasma.firebaseapp.com',
    projectId: 'paylas-yardimlasma',
    storageBucket: 'paylas-yardimlasma.firebasestorage.app',
    messagingSenderId: '45991107741',
    appId: '1:45991107741:web:c01a344016b05e61e24874',
    measurementId: 'G-7JF3PB27ZN',
  );
}
