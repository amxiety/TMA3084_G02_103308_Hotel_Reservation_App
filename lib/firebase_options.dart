
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    return android;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCh6ByTouz4eZl4BQxhQrufNjKvC_mKYMw',
    appId: '1:1016753615150:android:31243d10c5e9ba07edcabf',
    messagingSenderId: '1016753615150',
    projectId: 'luma-stay-lab-07',
    storageBucket: 'luma-stay-lab-07.firebasestorage.app',
  );
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBLfNbXCU-Sq_DbtM0adVxhUo3BUajQyPY',
    appId: '1:1016753615150:web:e9476a5a44550faaedcabf',
    messagingSenderId: '1016753615150',
    projectId: 'luma-stay-lab-07',
    authDomain: 'luma-stay-lab-07.firebaseapp.com',
    storageBucket: 'luma-stay-lab-07.firebasestorage.app',
    measurementId: 'G-MWM6Z88922',
  );
}
