import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:panom/models/ad.dart';
import 'package:panom/utils/dates.dart';
import 'package:panom/utils/image_processing.dart';
import 'package:panom/utils/validators.dart';

import 'support/fakes.dart';

void main() {
  test('doğrulama mesajları', () {
    expect(Validators.email(''), 'E-posta adresi gerekli.');
    expect(Validators.email('a@b'), 'Geçerli bir e-posta adresi girin.');
    expect(Validators.email(' a@b.co '), isNull);
    expect(Validators.title('abc'), 'Başlık en az 5 karakter olmalı.');
    expect(Validators.description('kısa'), isNotNull);
    expect(Validators.passwordScore('abc'), 1);
    expect(Validators.passwordScore('Abcdefg1!'), 4);
  });

  test('tarih etiketleri', () {
    final now = DateTime(2026, 12, 3, 15);
    expect(
      formatAdDate(DateTime(2026, 12, 3, 9, 5), now: now),
      'Bugün · 09:05',
    );
    expect(
      formatAdDate(DateTime(2026, 12, 2, 21, 10), now: now),
      'Dün · 21:10',
    );
    expect(formatAdDate(DateTime(2026, 11, 30), now: now), '30 Kas 2026');
  });

  test('arama Türkçe büyük-küçük harfe duyarsız', () {
    final ad = fakeAd(
      '1',
      title: 'IŞIKLI masa İKEA',
      createdAt: DateTime(2026),
    );
    expect(ad.matches('ışıklı'), isTrue);
    expect(ad.matches('ikea'), isTrue);
    expect(ad.matches('koltuk'), isFalse);
    expect(initialsOf('ilker ışık'), 'İI');
  });

  test('fotoğraf Firestore sınırının altına sıkıştırılır', () {
    final noisy = img.Image(width: 3000, height: 2000);
    for (final p in noisy) {
      final v = (p.x * 7919 + p.y * 104729) % 256;
      p.setRgb(v, (v * 31) % 256, (v * 17) % 256);
    }
    final source = img.encodeJpg(noisy, quality: 95);
    expect(shrinkPhoto(source).length, lessThanOrEqualTo(maxPhotoBytes));
    expect(shrinkCover(source).length, lessThanOrEqualTo(maxCoverBytes));
  });
}
