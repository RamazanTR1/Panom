# Tasarım ve mimari kararları

Kaynak: "Pano mobile app design" prototipi ve "Pano Tasarım Sistemi".

## Veri
- `users/{uid}`: ad, üyelik tarihi. E-posta yazılmaz (belgeyi tüm üyeler okur).
- `ads/{id}`: ilan alanları + küçük kapak görseli (en çok 120 KB).
- `ads/{id}/photos/{0..7}`: fotoğraflar (her biri en çok 700 KB).
- Fotoğraflar Firestore'da: Cloud Storage ücretli (Blaze) plan gerektirebiliyor.
- Ana sayfa en yeni 100 ilanı çeker.

## Prototipten bilinçli sapmalar
- Formda isteğe bağlı **Fiyat** ve **Konum** alanları var; prototip detayda
  gösteriyor ama formda sormuyordu.
- Paylaş düğmesi bağlantı değil ilan bilgisini kopyalar (web adresi yok).
- Yükleme iskeleti yanıp sönmez.
- Kayıt ekranında koşul metinleri onay kutusunun altında ayrı bağlantılar.
- Ana sayfanın alternatif liste görünümü yapılmadı (varsayılan kart görünümü).

## Teknik
- Flutter 3.50: `flutter/material.dart` kullanımdan kalktı; `material_ui` paketi.
- Firestore bölgesi europe-west3 (Frankfurt); sonradan değiştirilemez.
- E-posta girişi `firebase.json` > `auth` ile yönetilir.

## Görünüm (7 Aralık 2026)
- Uygulama içi ad "Panom".
- Logo aynı kâğıt + raptiye temelinde: gradyan zemin, gölge, kıvrık köşe,
  altın raptiye. Simgeler `tool/make_icons_test.dart` ile üretilir.
- + düğmesi yalnızca ana sayfada.
- Koyu mod: Sistem / Açık / Koyu, cihazda saklanır. Değişen renkler
  `PanoColors` tema uzantısında, sabit marka renkleri `AppColors`'ta.
- Üstteki 8 px ek boşluk tek yerden verilir (`app.dart`, MediaQuery).
- Fotoğraf eklerken alttan "Kamera ile çek / Galeriden seç" sayfası açılır.
  Android'de sistem kamerası kullanılır, ek izin istenmez.
