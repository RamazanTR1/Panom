# Backlog (son güncelleme: 7 Aralık 2026)

## Bitti
- Tüm ekranlar, Auth + Firestore servisleri, güvenlik kuralları, indeks.
- `flutter analyze` temiz; 14 birim/ekran testi, 13 kural testi geçti.
- iOS simülatörde emülatöre karşı uçtan uca test geçti; ekran görüntüleri
  `docs/ekran-goruntuleri/`.
- Bulut: Firebase projesi `panom-ilan-a60cc0` (europe-west3), e-posta girişi, kurallar ve indeks yüklendi; REST ile denendi.
- Uygulama adı "Panom", yenilenen logo ve uygulama simgeleri.
- Ana sayfada + (ilan yayınla) düğmesi, Profil'den koyu mod, 8 px ek üst boşluk.
- İlan fotoğrafı kamerayla da çekilebiliyor (gerçek cihazda denenmedi).
- Android sürüm APK'sı (`Panom.apk`, 7 Aralık).
- Proje `~/Projeler/panom` altına taşındı (iCloud dışı).

## Sırada
- Uçtan uca testi tamamla: çıkış adımı düzeltildi ama bellek yetmediği için
  koşu yarıda kesildi. `docs/ekran-goruntuleri/` eski görünümü gösteriyor.
- APK'yı gerçek bir Android cihazda dene (kayıt, ilan, fotoğraf seçme ve kamerayla çekme);
  Android'de hiç çalıştırılmadı.
- Play Store için kendi imza anahtarı (şu an debug anahtarıyla imzalı).

## Bilinen sınırlar
- Çevrimdışıyken yayınlama, bağlantı gelene kadar bekler.
- Hesap silme ekranı yok (gizlilik metni silmeden söz ediyor).
