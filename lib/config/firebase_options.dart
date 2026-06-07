import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: 'YOUR_API_KEY',
        appId: '1:000000000000:web:0000000000000000',
        messagingSenderId: '000000000000',
        projectId: 'laundry-app-00000',
        authDomain: 'laundry-app-00000.firebaseapp.com',
        storageBucket: 'laundry-app-00000.appspot.com',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: 'YOUR_ANDROID_API_KEY',
          appId: '1:000000000000:android:0000000000000000',
          messagingSenderId: '000000000000',
          projectId: 'laundry-app-00000',
          storageBucket: 'laundry-app-00000.appspot.com',
        );
      case TargetPlatform.iOS:
        return const FirebaseOptions(
          apiKey: 'YOUR_IOS_API_KEY',
          appId: '1:000000000000:ios:0000000000000000',
          messagingSenderId: '000000000000',
          projectId: 'laundry-app-00000',
          storageBucket: 'laundry-app-00000.appspot.com',
          iosBundleId: 'com.example.laundryApp',
        );
      default:
        return const FirebaseOptions(
          apiKey: 'YOUR_API_KEY',
          appId: '1:000000000000:web:0000000000000000',
          messagingSenderId: '000000000000',
          projectId: 'laundry-app-00000',
          storageBucket: 'laundry-app-00000.appspot.com',
        );
    }
  }
}
