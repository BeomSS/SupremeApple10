import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Firebase configuration options generated from `ios/Runner/GoogleService-Info.plist`.
/// Returns `null` on platforms not yet configured (e.g. Android before `google-services.json`).
class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static FirebaseOptions? get currentPlatformOrNull {
    if (kIsWeb) return null;
    if (Platform.isIOS) {
      return ios;
    }
    return null;
  }

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDk3meYRPZbk8UyHnB7Ej6rEOK13qt1hrY',
    appId: '1:92126219036:ios:9b38a3dadd06844f8348d9',
    messagingSenderId: '92126219036',
    projectId: 'supremeapple10',
    storageBucket: 'supremeapple10.firebasestorage.app',
    iosBundleId: 'com.beom.appleGame',
  );
}
