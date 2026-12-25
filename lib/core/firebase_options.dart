import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase options for project paylas-yardimlasma.
/// Android is configured (google-services.json in android/app/).
/// Web stays placeholder until the Web app is registered in the
/// Firebase console; main.dart then keeps web in demo mode.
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
    apiKey: 'PLACEHOLDER_API_KEY',
    authDomain: 'PLACEHOLDER.firebaseapp.com',
    projectId: 'PLACEHOLDER_PROJECT_ID',
    storageBucket: 'PLACEHOLDER.appspot.com',
    messagingSenderId: '000000000000',
    appId: '1:000000000000:web:PLACEHOLDER',
  );
}
