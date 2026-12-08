import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Firestore belge sınırı 1 MiB; güvenlik payı bırakıyoruz.
/// Aynı sınır firestore.rules içinde de denetlenir.
const maxPhotoBytes = 700 * 1024;
const maxCoverBytes = 120 * 1024;

/// Görseli verilen kenar ve bayt sınırına sığan bir JPEG'e dönüştürür.
/// `compute` ile ayrı bir isolate'ta çağrılabilmesi için üst düzey fonksiyon.
Uint8List shrinkToJpeg(
  Uint8List source, {
  required int maxSide,
  required int maxBytes,
}) {
  final decoded = img.decodeImage(source);
  if (decoded == null) {
    throw const FormatException('Görsel okunamadı.');
  }
  final upright = img.bakeOrientation(decoded);

  var side = maxSide;
  var quality = 80;
  while (true) {
    final longest = upright.width > upright.height
        ? upright.width
        : upright.height;
    final resized = longest <= side
        ? upright
        : img.copyResize(
            upright,
            width: upright.width >= upright.height ? side : null,
            height: upright.height > upright.width ? side : null,
            interpolation: img.Interpolation.average,
          );
    final bytes = img.encodeJpg(resized, quality: quality);
    if (bytes.length <= maxBytes) return bytes;
    if (quality > 50) {
      quality -= 10;
    } else {
      side = (side * 0.8).round();
    }
  }
}

Uint8List shrinkPhoto(Uint8List source) =>
    shrinkToJpeg(source, maxSide: 1280, maxBytes: maxPhotoBytes);

Uint8List shrinkCover(Uint8List source) =>
    shrinkToJpeg(source, maxSide: 640, maxBytes: maxCoverBytes);
