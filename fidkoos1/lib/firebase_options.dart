import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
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
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'KU_QOR_WEB_API_KEY',
    appId: 'KU_QOR_WEB_APP_ID',
    messagingSenderId: 'KU_QOR_SENDER_ID',
    projectId: 'KU_QOR_PROJECT_ID',
    authDomain: 'KU_QOR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'KU_QOR_PROJECT_ID.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'KU_QOR_ANDROID_API_KEY',
    appId: 'KU_QOR_ANDROID_APP_ID',
    messagingSenderId: 'KU_QOR_SENDER_ID',
    projectId: 'KU_QOR_PROJECT_ID',
    storageBucket: 'KU_QOR_PROJECT_ID.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'KU_QOR_IOS_API_KEY',
    appId: 'KU_QOR_IOS_APP_ID',
    messagingSenderId: 'KU_QOR_SENDER_ID',
    projectId: 'KU_QOR_PROJECT_ID',
    storageBucket: 'KU_QOR_PROJECT_ID.firebasestorage.app',
    iosBundleId: 'com.example.fidkoos1',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'KU_QOR_MACOS_API_KEY',
    appId: 'KU_QOR_MACOS_APP_ID',
    messagingSenderId: 'KU_QOR_SENDER_ID',
    projectId: 'KU_QOR_PROJECT_ID',
    storageBucket: 'KU_QOR_PROJECT_ID.firebasestorage.app',
    iosBundleId: 'com.example.fidkoos1',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'KU_QOR_WINDOWS_API_KEY',
    appId: 'KU_QOR_WINDOWS_APP_ID',
    messagingSenderId: 'KU_QOR_SENDER_ID',
    projectId: 'KU_QOR_PROJECT_ID',
    authDomain: 'KU_QOR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'KU_QOR_PROJECT_ID.firebasestorage.app',
  );
}