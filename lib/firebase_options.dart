import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart' show TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
        return linux;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:web:e7e5a5e5e5e5e5e5e5e5e5',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    authDomain: 'eki-fire.firebaseapp.com',
    storageBucket: 'eki-fire.firebasestorage.app',
    measurementId: 'G-MEASUREMENT_ID',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:android:e7e5a5e5e5e5e5e5e5e5e5',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    storageBucket: 'eki-fire.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:ios:e7e5a5e5e5e5e5e5e5e5e5',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    storageBucket: 'eki-fire.firebasestorage.app',
    iosBundleId: 'com.example.newsPortalApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:macos:e7e5a5e5e5e5e5e5e5e5e5',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    storageBucket: 'eki-fire.firebasestorage.app',
    iosBundleId: 'com.example.newsPortalApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:windows:e7e5a5e5e5e5e5e5e5e5e5',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    storageBucket: 'eki-fire.firebasestorage.app',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:linux:e7e5a5e5e5e5e5e5e5e5e5',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    storageBucket: 'eki-fire.firebasestorage.app',
  );
}
