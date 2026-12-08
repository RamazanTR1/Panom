import 'dart:typed_data';

import 'package:panom/services/app_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:panom/app.dart';
import 'package:panom/services/theme_controller.dart';
import 'package:panom/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

final _photo = img.encodeJpg(img.Image(width: 4, height: 4));

final _ads = [
  fakeAd('eski', title: 'Eski bisiklet', createdAt: DateTime(2026, 11)),
  fakeAd(
    'yeniki',
    ownerId: 'mert',
    ownerName: 'Mert Demir',
    title: 'Kiralık daire',
    category: 'Emlak',
    createdAt: DateTime(2026, 12),
  ),
];

Future<void> start(
  WidgetTester tester,
  FakeAuth auth,
  FakeAds ads, {
  ThemeController? theme,
  PhotoPicker? picker,
}) async {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    PanoApp(
      auth: auth,
      ads: ads,
      themeController: theme,
      pickPhotos: picker ?? (_, _) async => <Uint8List>[_photo],
      splashDuration: const Duration(milliseconds: 10),
    ),
  );
  await tester.pump(const Duration(milliseconds: 20));
  await tester.pumpAndSettle();
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('fotoğraf için kamera ya da galeri seçilir', (tester) async {
    final calls = <(PhotoSource, int)>[];
    await start(
      tester,
      FakeAuth(elif),
      FakeAds(),
      picker: (source, limit) async {
        calls.add((source, limit));
        return <Uint8List>[_photo];
      },
    );
    await tapOn(tester, find.text('İlan Ekle'));
    for (final option in ['photo-camera', 'photo-gallery']) {
      await tapOn(tester, find.byKey(const Key('add-photo')));
      await tapOn(tester, find.byKey(Key(option)));
    }
    expect(calls, [(PhotoSource.camera, 8), (PhotoSource.gallery, 7)]);
    expect(find.text('2 / 8'), findsOneWidget);
  });

  testWidgets('giriş doğrulaması ve başarılı giriş', (tester) async {
    await start(tester, FakeAuth(), FakeAds(_ads));
    await tapOn(tester, find.text('Giriş Yap'));
    expect(find.text('E-posta adresi gerekli.'), findsOneWidget);
    expect(find.text('Şifre gerekli.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-email')), 'a@b.co');
    await tester.enterText(find.byKey(const Key('login-password')), '123456');
    await tapOn(tester, find.text('Giriş Yap'));
    expect(find.text('Merhaba, Elif'), findsOneWidget);
  });

  testWidgets('kayıt koşul onayı ister, sonra ana sayfaya geçer', (
    tester,
  ) async {
    await start(tester, FakeAuth(), FakeAds());
    await tapOn(tester, find.text('Kayıt Ol'));
    Future<void> type(String key, String value) =>
        tester.enterText(find.byKey(Key(key)), value);
    await type('register-name', 'Deniz Ak');
    await type('register-email', 'deniz@ornek.co');
    await type('register-password', 'gizli123!');
    await type('register-repeat', 'gizli123!');
    await tapOn(tester, find.widgetWithText(FilledButton, 'Kayıt Ol'));
    expect(
      find.text('Devam etmek için koşulları kabul etmelisiniz.'),
      findsOneWidget,
    );

    await tapOn(tester, find.byType(Checkbox));
    await tapOn(tester, find.widgetWithText(FilledButton, 'Kayıt Ol'));
    expect(find.text('Merhaba, Deniz'), findsOneWidget);
    expect(find.text('Henüz yayında ilan yok'), findsOneWidget);
  });

  testWidgets('ilanlar tarih sırasında; arama filtreler', (tester) async {
    await start(tester, FakeAuth(elif), FakeAds(_ads));
    expect(find.text('2 ilan · en yeni önce'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Kiralık daire')).dy,
      lessThan(tester.getTopLeft(find.text('Eski bisiklet')).dy),
    );
    await tester.enterText(find.byKey(const Key('search')), 'bisiklet');
    await tester.pumpAndSettle();
    expect(find.text('Kiralık daire'), findsNothing);
    await tester.enterText(find.byKey(const Key('search')), 'uçak');
    await tester.pumpAndSettle();
    expect(find.text('Sonuç bulunamadı'), findsOneWidget);
  });

  testWidgets('başkasının ilanında düzenle/sil yok', (tester) async {
    await start(tester, FakeAuth(elif), FakeAds(_ads));
    await tapOn(tester, find.text('Kiralık daire'));
    expect(find.text('Açıklama'), findsOneWidget);
    expect(find.text('İlanı Sil'), findsNothing);
    expect(find.text('İlanı Düzenle'), findsNothing);
    expect(find.text('Bu ilan size ait'), findsNothing);
  });

  testWidgets('sahibi düzenler ve siler', (tester) async {
    final ads = FakeAds(_ads);
    await start(tester, FakeAuth(elif), ads);
    await tapOn(tester, find.text('İlanlarım'));
    expect(find.text('1 ilan yayında'), findsOneWidget);
    expect(find.text('Kiralık daire'), findsNothing);

    await tapOn(tester, find.text('Sil'));
    expect(find.text('İlanı silmek istiyor musunuz?'), findsOneWidget);
    await tapOn(tester, find.text('Evet, Sil'));
    expect(find.text('Henüz ilanınız bulunmuyor.'), findsOneWidget);
    expect(ads.all.map((a) => a.id), ['yeniki']);
  });

  testWidgets('yeni ilan doğrulanır, yayınlanır ve detayı açılır', (
    tester,
  ) async {
    final ads = FakeAds(_ads);
    await start(tester, FakeAuth(elif), ads);
    await tapOn(tester, find.text('İlan Ekle'));
    await tapOn(tester, find.byKey(const Key('ad-submit')));
    expect(find.text('En az bir fotoğraf ekleyin.'), findsOneWidget);
    expect(find.text('Bir kategori seçin.'), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('add-photo')));
    await tapOn(tester, find.byKey(const Key('photo-gallery')));
    await tester.enterText(
      find.byKey(const Key('ad-title')),
      'Satılık çalışma masası',
    );
    await tapOn(tester, find.byKey(const Key('ad-category')));
    await tapOn(tester, find.widgetWithText(ListTile, 'Ev & Yaşam'));
    await tester.enterText(
      find.byKey(const Key('ad-description')),
      'Çok az kullanıldı, çiziksiz ve sağlam.',
    );
    await tapOn(tester, find.byKey(const Key('ad-submit')));

    expect(ads.all.first.title, 'Satılık çalışma masası');
    expect(find.text('Bu ilan size ait'), findsOneWidget);
    expect(find.text('İlanı Düzenle'), findsOneWidget);
  });

  testWidgets('çıkış onayı giriş ekranına döndürür', (tester) async {
    await start(tester, FakeAuth(elif), FakeAds(_ads));
    await tapOn(tester, find.text('Profil'));
    await tapOn(tester, find.text('Çıkış Yap'));
    await tapOn(tester, find.widgetWithText(FilledButton, 'Çıkış Yap'));
    expect(find.text('Tekrar Hoş Geldiniz'), findsOneWidget);
  });

  testWidgets('ana sayfadaki + düğmesi ilan formunu açar', (tester) async {
    await start(tester, FakeAuth(elif), FakeAds(_ads));
    await tapOn(tester, find.byKey(const Key('home-add')));
    expect(find.text('Yeni İlan Oluştur'), findsOneWidget);
    expect(find.byKey(const Key('home-add')), findsNothing);
  });

  testWidgets('profilden koyu görünüm seçilir ve saklanır', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final theme = await ThemeController.load();
    await start(tester, FakeAuth(elif), FakeAds(_ads), theme: theme);
    PanoColors colors() => tester.element(find.byType(NavigationBar)).colors;
    expect(colors(), PanoColors.light);

    await tapOn(tester, find.text('Profil'));
    await tapOn(tester, find.byKey(const Key('theme-dark')));
    expect(colors(), PanoColors.dark);
    expect((await ThemeController.load()).value, ThemeMode.dark);
  });
}
