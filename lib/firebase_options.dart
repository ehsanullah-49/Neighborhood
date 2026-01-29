import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Web configuration from user's index.html
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDThy753bR7AVzzKFIiR3FpH62cHw3hkas',
    appId: '1:376189529085:web:50f981dee76d86879f8794',
    messagingSenderId: '376189529085',
    projectId: 'quizzle-demo-44fbd',
    authDomain: 'quizzle-demo-44fbd.firebaseapp.com',
    databaseURL: 'https://quizzle-demo-44fbd-default-rtdb.firebaseio.com',
    storageBucket: 'quizzle-demo-44fbd.firebasestorage.app',
    measurementId: 'G-LDZKSK56ML',
  );

  // Android configuration from user's google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDV8JQrYgZlvSarinK6YDrDIASerLnUNFg',
    appId: '1:376189529085:android:e1a84546d109b5df9f8794',
    messagingSenderId: '376189529085',
    projectId: 'quizzle-demo-44fbd',
    storageBucket: 'quizzle-demo-44fbd.firebasestorage.app',
    databaseURL: 'https://quizzle-demo-44fbd-default-rtdb.firebaseio.com',
  );

  // iOS configuration - using web values as placeholders
  // You can update these with actual iOS values from Firebase Console
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDThy753bR7AVzzKFIiR3FpH62cHw3hkas',
    appId: '1:376189529085:ios:PLACEHOLDER',
    messagingSenderId: '376189529085',
    projectId: 'quizzle-demo-44fbd',
    storageBucket: 'quizzle-demo-44fbd.firebasestorage.app',
    iosBundleId: 'com.example.neighborhoodApp',
    databaseURL: 'https://quizzle-demo-44fbd-default-rtdb.firebaseio.com',
  );

  // macOS configuration - using web values as placeholders
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDThy753bR7AVzzKFIiR3FpH62cHw3hkas',
    appId: '1:376189529085:ios:PLACEHOLDER',
    messagingSenderId: '376189529085',
    projectId: 'quizzle-demo-44fbd',
    storageBucket: 'quizzle-demo-44fbd.firebasestorage.app',
    iosBundleId: 'com.example.neighborhoodApp',
    databaseURL: 'https://quizzle-demo-44fbd-default-rtdb.firebaseio.com',
  );

  // Windows configuration - using web values as placeholders
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDThy753bR7AVzzKFIiR3FpH62cHw3hkas',
    appId: '1:376189529085:web:50f981dee76d86879f8794',
    messagingSenderId: '376189529085',
    projectId: 'quizzle-demo-44fbd',
    authDomain: 'quizzle-demo-44fbd.firebaseapp.com',
    storageBucket: 'quizzle-demo-44fbd.firebasestorage.app',
    measurementId: 'G-LDZKSK56ML',
  );
}
