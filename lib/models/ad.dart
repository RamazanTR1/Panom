import 'dart:typed_data';

const categories = <String>[
  'Emlak',
  'Vasıta',
  'Elektronik',
  'Ev & Yaşam',
  'İş İlanları',
  'Ders & Eğitim',
  'Hizmetler',
  'Spor & Hobi',
  'Kayıp & Bulunan',
  'Etkinlik',
];

const maxPhotos = 8;

class Ad {
  const Ad({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.category,
    required this.description,
    required this.createdAt,
    this.updatedAt,
    this.location = '',
    this.price = '',
    this.cover,
    this.photoCount = 0,
  });

  final String id;
  final String ownerId;
  final String ownerName;
  final String title;
  final String category;
  final String description;
  final String location;
  final String price;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Listede gösterilen küçük kapak görseli.
  final Uint8List? cover;
  final int photoCount;

  /// Kartlarda gösterilen kısa özet: açıklamanın ilk satırı.
  String get summary => description.split('\n').first;

  String get number {
    final head = id.length > 6 ? id.substring(0, 6) : id;
    return '#PN-${head.toUpperCase()}';
  }

  bool matches(String query) {
    final needle = turkishLower(query.trim());
    if (needle.isEmpty) return true;
    return turkishLower('$title $description $category $location')
        .contains(needle);
  }
}

/// `toLowerCase` Türkçe I/İ harflerini yanlış çevirir; önce onları eşliyoruz.
String turkishLower(String value) =>
    value.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

/// İlan formundan depoya giden veri.
class AdDraft {
  const AdDraft({
    required this.title,
    required this.category,
    required this.description,
    required this.photos,
    this.location = '',
    this.price = '',
  });

  final String title;
  final String category;
  final String description;
  final String location;
  final String price;

  /// Sıkıştırılmış JPEG baytları; ilki kapak görseli olur.
  final List<Uint8List> photos;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.memberSince,
  });

  final String id;
  final String name;
  final String email;
  final DateTime? memberSince;

  String get initials => initialsOf(name);
}

String initialsOf(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  final letters = parts.length == 1
      ? parts.first.substring(0, 1)
      : parts.first.substring(0, 1) + parts.last.substring(0, 1);
  return letters.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
}

class OwnerProfile {
  const OwnerProfile({this.memberSince, this.adCount = 0});

  final DateTime? memberSince;
  final int adCount;
}
