import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart' show TargetPlatform;

/// Firebase configuration - eki-fire project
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
          'DefaultFirebaseOptions is not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:web:9ee9fd8fc0f707f9a919ff',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    authDomain: 'eki-fire.firebaseapp.com',
    databaseURL: 'https://eki-fire.firebaseio.com',
    storageBucket: 'eki-fire.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:android:9ee9fd8fc0f707f9a919ff',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    databaseURL: 'https://eki-fire.firebaseio.com',
    storageBucket: 'eki-fire.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:ios:9ee9fd8fc0f707f9a919ff',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    databaseURL: 'https://eki-fire.firebaseio.com',
    storageBucket: 'eki-fire.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:macos:9ee9fd8fc0f707f9a919ff',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    databaseURL: 'https://eki-fire.firebaseio.com',
    storageBucket: 'eki-fire.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:windows:9ee9fd8fc0f707f9a919ff',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    databaseURL: 'https://eki-fire.firebaseio.com',
    storageBucket: 'eki-fire.firebasestorage.app',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyBTWVQOb28ANdtSelIKYoqIVWO1uGJWriw',
    appId: '1:499651678958:linux:9ee9fd8fc0f707f9a919ff',
    messagingSenderId: '499651678958',
    projectId: 'eki-fire',
    databaseURL: 'https://eki-fire.firebaseio.com',
    storageBucket: 'eki-fire.firebasestorage.app',
  );
}
