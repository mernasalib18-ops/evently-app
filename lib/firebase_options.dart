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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB47JdgV4nMwYjSMWFNwlm2pZCKIR0Hs7w',
    appId: '1:777315447415:web:dd1bedaddeec1c88fc7914',
    messagingSenderId: '777315447415',
    projectId: 'evently-5abdf',
    authDomain: 'evently-5abdf.firebaseapp.com',
    storageBucket: 'evently-5abdf.firebasestorage.app',
    measurementId: 'G-7LX2WL00HH',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB47JdgV4nMwYjSMWFNwIm2pZCKiR0Hs7w',
    appId: '1:777315447415:android:1d7e19967c604a63fc7914',
    messagingSenderId: '777315447415',
    projectId: 'evently-5abdf',
    storageBucket: 'evently-5abdf.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB47JdgV4nMwYjSMWFNwlm2pZCKIR0Hs7w',
    appId: '1:777315447415:ios:6dadf71d46fa8802fc7914',
    messagingSenderId: '777315447415',
    projectId: 'evently-5abdf',
    storageBucket: 'evently-5abdf.firebasestorage.app',
    iosBundleId: 'com.example.untitled1',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyB47JdgV4nMwYjSMWFNwlm2pZCKIR0Hs7w',
    appId: '1:777315447415:ios:6dadf71d46fa8802fc7914',
    messagingSenderId: '777315447415',
    projectId: 'evently-5abdf',
    storageBucket: 'evently-5abdf.firebasestorage.app',
    iosBundleId: 'com.example.untitled1',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyB47JdgV4nMwYjSMWFNwlm2pZCKIR0Hs7w',
    appId: '1:777315447415:web:203092d9f879964cfc7914',
    messagingSenderId: '777315447415',
    projectId: 'evently-5abdf',
    authDomain: 'evently-5abdf.firebaseapp.com',
    storageBucket: 'evently-5abdf.firebasestorage.app',
    measurementId: 'G-KC399ZPWE7',
  );
}
