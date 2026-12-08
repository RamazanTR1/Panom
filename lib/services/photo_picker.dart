import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../utils/image_processing.dart';
import 'app_services.dart';

/// Kameradan bir fotoğraf çektirir ya da galeriden en fazla [limit] fotoğraf
/// seçtirir; sonucu sıkıştırır.
Future<List<Uint8List>> pickDevicePhotos(PhotoSource source, int limit) async {
  final picker = ImagePicker();
  final List<XFile> files;
  // pickMultiImage 2'den küçük sınır kabul etmez.
  if (source == PhotoSource.camera || limit == 1) {
    final one = await picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    files = [?one];
  } else {
    files = await picker.pickMultiImage(
      limit: limit,
      maxWidth: 1600,
      maxHeight: 1600,
    );
  }
  return [
    for (final file in files.take(limit))
      await compute(shrinkPhoto, await file.readAsBytes()),
  ];
}
