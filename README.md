# Panom

Kayıtlı kullanıcıların ilan yayınladığı dijital ilan panosu. Flutter + Firebase
(Authentication ve Cloud Firestore).

| İstenen | Nerede |
|---|---|
| Kayıtlı kullanıcılar | E-posta/şifre ile kayıt ve giriş |
| Herkes yalnızca kendi ilanını ekler, siler, değiştirir | `firestore.rules` (sunucuda zorlanır) |
| Bütün kullanıcılar ilanları ve detayları görür | `firestore.rules`, ana sayfa, detay |
| Tarih sırasında liste, tıklayınca detay | `lib/screens/home_screen.dart`, `detail_screen.dart` |
| Bulut veritabanı | Cloud Firestore  |

## Çalıştırma

Flutter `~/development/flutter` altında kurulu.

```sh
export PATH=$HOME/development/flutter/bin:$PATH
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
flutter run                       # bulut: Firebase projesi panom-ilan-a60cc0
flutter build apk --release       # Android paketi
```

Yerel emülatörle (Java gerekir): `firebase emulators:start --project demo-panom`
ve `flutter run --dart-define=EMULATOR=true`.

Bulut: bölge europe-west3. Kural veya indeks
değişince `firebase deploy --only firestore`.

## Testler

```sh
flutter analyze
flutter test                                  # birim + ekran testleri
(cd rules-test && npm install && npm test)    # güvenlik kuralları
# Uçtan uca (yalnızca demo-panom; emülatör verisini siler):
firebase emulators:exec --project demo-panom --only auth,firestore \
  "flutter drive -d <simülatör> --driver=test_driver/integration_test.dart \
   --target=integration_test/app_flow_test.dart --dart-define=EMULATOR=true"
```
