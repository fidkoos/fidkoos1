import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'Hadda waa Web (Chrome) kaliya.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBuB2xpgutbFJVnOUgThWxoLW5PKr-YHQw',
    appId: '1:638008412653:web:a8c142148ebdd38faf3fe4',
    messagingSenderId: '638008412653',
    projectId: 'abdihafid-23c62',
    authDomain: 'abdihafid-23c62.firebaseapp.com',
    storageBucket: 'abdihafid-23c62.firebasestorage.app',
    measurementId: 'G-CQXPGHGRPB',
  );
}