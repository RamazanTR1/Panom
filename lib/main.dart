import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/ad_repository.dart';
import 'services/auth_service.dart';
import 'services/photo_picker.dart';
import 'services/theme_controller.dart';

/// Emülatör adresi. Gerçek cihazda bilgisayarın yerel IP'sini verin:
/// `--dart-define=EMULATOR_HOST=192.168.1.20`
const _emulatorHost = String.fromEnvironment('EMULATOR_HOST');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await connectFirebase();
  final theme = await ThemeController.load();
  runApp(
    PanoApp(
      auth: FirebaseAuthService(
        FirebaseAuth.instance,
        FirebaseFirestore.instance,
      ),
      ads: FirestoreAdRepository(FirebaseFirestore.instance),
      pickPhotos: pickDevicePhotos,
      themeController: theme,
    ),
  );
}

Future<void> connectFirebase() async {
  final options = DefaultFirebaseOptions.currentPlatform;
  await Firebase.initializeApp(options: options);

  if (!useEmulator) return;
  final host = _emulatorHost.isNotEmpty
      ? _emulatorHost
      : defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : '127.0.0.1';
  await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
}
