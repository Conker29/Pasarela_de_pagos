import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
   apiKey: "AIzaSyC7XzUIVdi1OmSC7mVCEKcmvdvSOEx-yOg",
   authDomain: "login-auth-99b3d.firebaseapp.com",
   projectId: "login-auth-99b3d",
   storageBucket: "login-auth-99b3d.firebasestorage.app",
   messagingSenderId: "864021650201",
   appId: "1:864021650201:web:35a135dd180e588acb8388"
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC7XzUIVdi1OmSC7mVCEKcmvdvSOEx-yOg',
    appId: '1:864021650201:web:35a135dd180e588acb8388',
    messagingSenderId: '864021650201',
    projectId: 'login-auth-99b3d',
    storageBucket: 'login-auth-99b3d.firebasestorage.app',
  );

}
