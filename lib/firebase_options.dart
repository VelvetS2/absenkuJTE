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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBBNXi8OB9XztSTtz3yB0bkn-BU0Z4cwgU',
    appId: '1:480888255812:web:ab4e49b2b3587a92431311',
    messagingSenderId: '480888255812',
    projectId: 'sistem-absensi-b7e92',
    authDomain: 'sistem-absensi-b7e92.firebaseapp.com',
    storageBucket: 'sistem-absensi-b7e92.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBfjZkwrsXF_jscw-5MFAosyMIpJGIunXk',
    appId: '1:480888255812:android:da39c3a3865d2ec3431311',
    messagingSenderId: '480888255812',
    projectId: 'sistem-absensi-b7e92',
    storageBucket: 'sistem-absensi-b7e92.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'placeholder-api-key',
    appId: 'placeholder-app-id',
    messagingSenderId: 'placeholder-sender-id',
    projectId: 'placeholder-project-id',
    storageBucket: 'placeholder-storage-bucket',
    iosBundleId: 'placeholder-ios-bundle-id',
  );
}
