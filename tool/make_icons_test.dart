// Uygulama simgelerini logodan üretir:
//   flutter test tool/make_icons_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:panom/widgets/logo.dart';

Future<void> render(
  String path,
  int px,
  PanoLogoPainter painter, {
  double scale = 1,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final side = px * scale;
  canvas.translate((px - side) / 2, (px - side) / 2);
  painter.paint(canvas, ui.Size.square(side));
  final image = await recorder.endRecording().toImage(px, px);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  testWidgets('simgeleri üret', (tester) async {
    await tester.runAsync(() async {
      const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      final sizes = RegExp(r'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png$');
      for (final file in Directory(ios).listSync()) {
        final match = sizes.firstMatch(file.path);
        if (match == null) continue;
        final px = (double.parse(match[1]!) * int.parse(match[2]!)).round();
        await render(file.path, px, const PanoLogoPainter(rounded: false));
      }

      const res = 'android/app/src/main/res';
      for (final (density, factor) in [
        ('mdpi', 1.0),
        ('hdpi', 1.5),
        ('xhdpi', 2.0),
        ('xxhdpi', 3.0),
        ('xxxhdpi', 4.0),
      ]) {
        final dir = '$res/mipmap-$density';
        await render(
          '$dir/ic_launcher.png',
          (48 * factor).round(),
          const PanoLogoPainter(),
        );
        // Uyarlanabilir simge: 108dp tuval, ortadaki güvenli alanda işaret.
        await render(
          '$dir/ic_launcher_foreground.png',
          (108 * factor).round(),
          const PanoLogoPainter(tile: false),
          scale: 0.72,
        );
        await render(
          '$dir/ic_launcher_background.png',
          (108 * factor).round(),
          const PanoLogoPainter(mark: false, rounded: false),
        );
      }
      File('$res/mipmap-anydpi-v26/ic_launcher.xml')
        ..createSync(recursive: true)
        ..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
''');
      await render('build/logo.png', 512, const PanoLogoPainter());
      await render(
        'build/logo-inverted.png',
        512,
        const PanoLogoPainter(inverted: true),
      );
    });
  });
}
