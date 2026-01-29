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
    apiKey: 'API_KEY',
    appId: 'API_KEY',
    messagingSenderId: 'API_KEY',
    projectId: 'Project_Name',
    authDomain: 'Project_Name',
    databaseURL: 'Database_Project_URL',
    storageBucket: 'API_KEY',
    measurementId: 'API_KEY',
  );

  // Android configuration from user's google-services.json
  static const FirebaseOptions android = FirebaseOptions(
     apiKey: 'API_KEY',
    appId: 'API_KEY',
    messagingSenderId: 'API_KEY',
    projectId: 'Project_Name',
    authDomain: 'Project_Name',
    databaseURL: 'Database_Project_URL',
    storageBucket: 'API_KEY',
    measurementId: 'API_KEY',
  );

  // iOS configuration - using web values as placeholders
  // You can update these with actual iOS values from Firebase Console
  static const FirebaseOptions ios = FirebaseOptions(
     apiKey: 'API_KEY',
    appId: 'API_KEY',
    messagingSenderId: 'API_KEY',
    projectId: 'Project_Name',
    authDomain: 'Project_Name',
    databaseURL: 'Database_Project_URL',
    storageBucket: 'API_KEY',
    measurementId: 'API_KEY',
  );

  // macOS configuration - using web values as placeholders
  static const FirebaseOptions macos = FirebaseOptions(
     apiKey: 'API_KEY',
    appId: 'API_KEY',
    messagingSenderId: 'API_KEY',
    projectId: 'Project_Name',
    authDomain: 'Project_Name',
    databaseURL: 'Database_Project_URL',
    storageBucket: 'API_KEY',
    measurementId: 'API_KEY',
  );

  // Windows configuration - using web values as placeholders
  static const FirebaseOptions windows = FirebaseOptions(
     apiKey: 'API_KEY',
    appId: 'API_KEY',
    messagingSenderId: 'API_KEY',
    projectId: 'Project_Name',
    authDomain: 'Project_Name',
    databaseURL: 'Database_Project_URL',
    storageBucket: 'API_KEY',
    measurementId: 'API_KEY',
  );
}
