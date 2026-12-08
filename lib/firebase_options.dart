// Firebase uygulama ayarları (gizli değildir; erişimi firestore.rules korur).
// Yerel emülatör için: --dart-define=EMULATOR=true
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

const useEmulator = bool.fromEnvironment('EMULATOR');

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    final android = defaultTargetPlatform == TargetPlatform.android;
    return FirebaseOptions(
      apiKey: android
          ? 'AIzaSyDkb7yyHKWR4xrYmDCdUdHonPBrnGJAce8'
          : 'AIzaSyAS6N7n7roZdI8_p0q56nnlPodd8GezmS0',
      appId: android
          ? '1:582500211630:android:70b9190d77457b765e063f'
          : '1:582500211630:ios:5282069280b8d7af5e063f',
      messagingSenderId: '582500211630',
      projectId: useEmulator ? 'demo-panom' : 'panom-ilan-a60cc0',
      iosBundleId: 'com.panom.panom',
    );
  }
}
