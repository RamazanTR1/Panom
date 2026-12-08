// Gerçek Auth + Firestore emülatörüne karşı uçtan uca akış.
// Önce: firebase emulators:start
// DİKKAT: emülatördeki tüm veriyi siler.
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:panom/app.dart';
import 'package:panom/firebase_options.dart';
import 'package:panom/main.dart';
import 'package:panom/models/ad.dart';
import 'package:panom/services/ad_repository.dart';
import 'package:panom/services/auth_service.dart';
import 'package:panom/utils/image_processing.dart';

Uint8List photo(int r, int g, int b) {
  final image = img.Image(width: 900, height: 600);
  img.fill(image, color: img.ColorRgb8(r, g, b));
  img.fillCircle(
    image,
    x: 620,
    y: 220,
    radius: 150,
    color: img.ColorRgb8(255, 255, 255),
  );
  img.fillRect(
    image,
    x1: 0,
    y1: 430,
    x2: 900,
    y2: 600,
    color: img.ColorRgb8(r ~/ 2, g ~/ 2, b ~/ 2),
  );
  return shrinkPhoto(img.encodeJpg(image));
}

Future<void> wipeEmulators() async {
  final client = HttpClient();
  final project = DefaultFirebaseOptions.currentPlatform.projectId;
  for (final url in [
    'http://127.0.0.1:8080/emulator/v1/projects/$project/databases/(default)/documents',
    'http://127.0.0.1:9099/emulator/v1/projects/$project/accounts',
  ]) {
    final response = await (await client.deleteUrl(Uri.parse(url))).close();
    expect(response.statusCode, 200);
    await response.drain<void>();
  }
  client.close();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('kayıt, ilan yayınlama, sahiplik, düzenleme, silme', (
    tester,
  ) async {
    // Gerçek bulut projesinde asla çalışmasın: test veri siler ve yazar.
    expect(
      DefaultFirebaseOptions.currentPlatform.projectId,
      startsWith('demo-'),
    );
    await connectFirebase();
    await wipeEmulators();
    await FirebaseAuth.instance.signOut();

    final auth = FirebaseAuthService(
      FirebaseAuth.instance,
      FirebaseFirestore.instance,
    );
    final ads = FirestoreAdRepository(FirebaseFirestore.instance);

    // Başka bir kullanıcının ilanları.
    await auth.register('Mert Demir', 'mert@ornek.co', 'gizli123!');
    String? mertAd;
    for (final (title, category, price, color) in [
      ('Canon AE-1 analog fotoğraf makinesi', 'Elektronik', '6.750 TL', 90),
      ('Moda’da eşyalı 1+1 kiralık daire', 'Emlak', '28.000 TL / ay', 180),
    ]) {
      mertAd = await ads.create(
        AdDraft(
          title: title,
          category: category,
          price: price,
          location: 'Kadıköy, İstanbul',
          description: 'Temiz durumda.\nDetaylar için mesaj gönderebilirsiniz.',
          photos: [photo(color, 120, 200), photo(200, color, 90)],
        ),
        auth.currentUser!,
      );
    }
    await auth.signOut();

    Future<void> settle([int frames = 20]) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 150 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(finder, findsWidgets);
    }

    Future<void> tapOn(Finder finder) async {
      await waitFor(finder);
      await tester.ensureVisible(finder.first);
      await settle(3);
      await tester.tap(finder.first);
      await settle(8);
    }

    Future<void> type(String key, String text) async {
      final finder = find.byKey(Key(key));
      await tester.ensureVisible(finder);
      await tester.enterText(finder, text);
      await tester.pump();
    }

    Future<void> shot(String name) async {
      FocusManager.instance.primaryFocus?.unfocus();
      ScaffoldMessenger.maybeOf(tester.element(find.byType(Scaffold).first))
          ?.removeCurrentSnackBar();
      await settle(15);
      await binding.takeScreenshot(name);
    }

    await tester.pumpWidget(
      PanoApp(
        auth: auth,
        ads: ads,
        pickPhotos: (_, _) async => [photo(30, 140, 110), photo(60, 90, 160)],
      ),
    );
    await tester.pump();
    await binding.takeScreenshot('01-acilis');
    await settle(30);
    await shot('02-giris');

    await tapOn(find.text('Kayıt Ol'));
    await type('register-name', 'Elif Yılmaz');
    await type('register-email', 'elif@ornek.co');
    await type('register-password', 'Gizli123!');
    await type('register-repeat', 'Gizli123!');
    await tapOn(find.byType(Checkbox));
    await shot('03-kayit');
    await tapOn(find.widgetWithText(FilledButton, 'Kayıt Ol'));
    await waitFor(find.text('Merhaba, Elif'));
    await waitFor(find.text('2 ilan · en yeni önce'));
    await shot('04-ana-sayfa');

    // Başkasının ilanı: görülebilir, değiştirilemez.
    await tapOn(find.text('Canon AE-1 analog fotoğraf makinesi'));
    await waitFor(find.text('1 / 2'));
    expect(find.text('İlanı Sil'), findsNothing);
    await shot('05-detay-ziyaretci');
    await expectLater(ads.delete(mertAd!), throwsA(isA<AppException>()));
    await tapOn(find.byTooltip('Geri'));

    // Kendi ilanını yayınla.
    await tapOn(find.text('İlan Ekle'));
    await shot('06-ilan-formu-bos');
    await tapOn(find.byKey(const Key('add-photo')));
    await tapOn(find.byKey(const Key('photo-gallery')));
    await type('ad-title', 'Az kullanılmış şehir bisikleti');
    await tapOn(find.byKey(const Key('ad-category')));
    await tapOn(find.widgetWithText(ListTile, 'Spor & Hobi'));
    await type('ad-price', '4.500 TL');
    await type('ad-location', 'Kadıköy, İstanbul');
    await type(
      'ad-description',
      'Bakımı yeni yapıldı.\nLastikler ve frenler sorunsuz durumda.',
    );
    await shot('07-ilan-formu-dolu');
    await tapOn(find.byKey(const Key('ad-submit')));
    await waitFor(find.text('Bu ilan size ait'));
    await waitFor(find.text('1 / 2'));
    await shot('08-detay-sahibi');

    // Düzenle.
    await tapOn(find.text('İlanı Düzenle'));
    await waitFor(find.text('2 / 8'));
    await type('ad-title', 'Şehir bisikleti, bakımlı');
    await tapOn(find.byKey(const Key('ad-submit')));
    await waitFor(find.text('Şehir bisikleti, bakımlı'));
    await tapOn(find.byTooltip('Geri'));
    await waitFor(find.text('3 ilan · en yeni önce'));
    await shot('09-ana-sayfa-yeni');

    await tapOn(find.text('İlanlarım'));
    await waitFor(find.text('1 ilan yayında'));
    await shot('10-ilanlarim');

    await tapOn(find.text('Profil'));
    await shot('11-profil');
    await tapOn(find.text('Hesap Ayarları'));
    await shot('12-ayarlar');
    await tapOn(find.byType(BackButton));

    // Koyu görünüm.
    await tapOn(find.text('Profil'));
    await tapOn(find.byKey(const Key('theme-dark')));
    await shot('14-koyu-profil');
    await tapOn(find.text('Ana Sayfa'));
    await shot('15-koyu-ana-sayfa');
    await tapOn(find.text('Şehir bisikleti, bakımlı'));
    await shot('16-koyu-detay');
    await tapOn(find.byTooltip('Geri'));
    await tapOn(find.byKey(const Key('home-add')));
    await shot('17-koyu-form');

    // Sil.
    await tapOn(find.text('İlanlarım').last);
    await tapOn(find.text('Sil'));
    await shot('13-silme-onayi');
    await tapOn(find.text('Evet, Sil'));
    await waitFor(find.text('Henüz ilanınız bulunmuyor.'));

    // Çıkış ve yeniden giriş.
    // "İlan silindi" bildirimi alttaki düğmeyi örtmesin.
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
        .removeCurrentSnackBar();
    await tapOn(find.text('Profil'));
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await settle(8);
    await tapOn(find.text('Çıkış Yap'));
    await tapOn(find.widgetWithText(FilledButton, 'Çıkış Yap'));
    await waitFor(find.text('Tekrar Hoş Geldiniz'));
    await type('login-email', 'elif@ornek.co');
    await type('login-password', 'Gizli123!');
    await tapOn(find.widgetWithText(FilledButton, 'Giriş Yap'));
    await waitFor(find.text('2 ilan · en yeni önce'));
  });
}
