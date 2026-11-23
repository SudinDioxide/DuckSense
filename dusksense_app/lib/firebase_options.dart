// File generated for DuskSense Firebase Integration
// ignore_for_file: type=lint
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
      case TargetPlatform.windows:
        return windows;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAHmQAxCuxNPFzJZMrnMR7pGguErtiSs5w',
    appId: '1:283340609153:web:8c47ddc4b91b91236b5f80',
    messagingSenderId: '283340609153',
    projectId: 'ducksense-app',
    authDomain: 'ducksense-app.firebaseapp.com',
    databaseURL: 'https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'ducksense-app.firebasestorage.app',
    measurementId: 'G-CD4LEBZY3G',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAHmQAxCuxNPFzJZMrnMR7pGguErtiSs5w',
    appId: '1:283340609153:web:8c47ddc4b91b91236b5f80',
    messagingSenderId: '283340609153',
    projectId: 'ducksense-app',
    databaseURL: 'https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'ducksense-app.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAHmQAxCuxNPFzJZMrnMR7pGguErtiSs5w',
    appId: '1:283340609153:web:8c47ddc4b91b91236b5f80',
    messagingSenderId: '283340609153',
    projectId: 'ducksense-app',
    authDomain: 'ducksense-app.firebaseapp.com',
    databaseURL: 'https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'ducksense-app.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAHmQAxCuxNPFzJZMrnMR7pGguErtiSs5w',
    appId: '1:283340609153:web:8c47ddc4b91b91236b5f80',
    messagingSenderId: '283340609153',
    projectId: 'ducksense-app',
    databaseURL: 'https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'ducksense-app.firebasestorage.app',
  );
}
