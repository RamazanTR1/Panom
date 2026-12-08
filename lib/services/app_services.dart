import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'ad_repository.dart';
import 'auth_service.dart';
import 'theme_controller.dart';

enum PhotoSource { camera, gallery }

typedef PhotoPicker = Future<List<Uint8List>> Function(
  PhotoSource source,
  int limit,
);

/// Servisleri widget ağacına dağıtır; testlerde sahteleriyle değiştirilir.
class AppServices extends InheritedWidget {
  const AppServices({
    super.key,
    required this.auth,
    required this.ads,
    required this.pickPhotos,
    required this.theme,
    required super.child,
  });

  final AuthService auth;
  final AdRepository ads;
  final PhotoPicker pickPhotos;
  final ThemeController theme;

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()!;

  @override
  bool updateShouldNotify(AppServices oldWidget) => false;
}
