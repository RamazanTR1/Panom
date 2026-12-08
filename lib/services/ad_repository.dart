import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/ad.dart';
import '../utils/image_processing.dart';
import 'auth_service.dart';

abstract class AdRepository {
  /// Tüm ilanlar, en yeni önce.
  Stream<List<Ad>> watchAll();

  /// Yalnızca [ownerId] kullanıcısının ilanları, en yeni önce.
  Stream<List<Ad>> watchByOwner(String ownerId);

  /// İlan silinirse `null` yayınlar.
  Stream<Ad?> watchAd(String id);

  Future<List<Uint8List>> loadPhotos(String adId);
  Future<OwnerProfile> loadOwner(String ownerId);

  Future<String> create(AdDraft draft, AppUser owner);
  Future<void> update(String id, AdDraft draft, AppUser owner);
  Future<void> delete(String id);
}

/// Veri modeli:
/// - `ads/{adId}`: ilan alanları + küçük kapak görseli
/// - `ads/{adId}/photos/{0..7}`: tam boy fotoğraflar (Blob)
/// - `users/{uid}`: ad ve üyelik tarihi
///
/// Fotoğraflar Firestore'da tutulur; Cloud Storage ücretli plan gerektirir.
class FirestoreAdRepository implements AdRepository {
  FirestoreAdRepository(this._db);

  final FirebaseFirestore _db;

  /// Ana sayfada çekilen en fazla ilan sayısı.
  static const feedLimit = 100;

  CollectionReference<Map<String, dynamic>> get _ads => _db.collection('ads');

  Ad _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Ad(
      id: doc.id,
      ownerId: data['ownerId'] as String? ?? '',
      ownerName: data['ownerName'] as String? ?? '',
      title: data['title'] as String? ?? '',
      category: data['category'] as String? ?? '',
      description: data['description'] as String? ?? '',
      location: data['location'] as String? ?? '',
      price: data['price'] as String? ?? '',
      // Sunucu damgası henüz dönmediyse (yerel yazım) şimdiki zaman.
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      cover: (data['cover'] as Blob?)?.bytes,
      photoCount: data['photoCount'] as int? ?? 0,
    );
  }

  List<Ad> _fromQuery(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      snapshot.docs.map(_fromDoc).toList();

  @override
  Stream<List<Ad>> watchAll() => _ads
      .orderBy('createdAt', descending: true)
      .limit(feedLimit)
      .snapshots()
      .map(_fromQuery);

  @override
  Stream<List<Ad>> watchByOwner(String ownerId) => _ads
      .where('ownerId', isEqualTo: ownerId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(_fromQuery);

  @override
  Stream<Ad?> watchAd(String id) =>
      _ads.doc(id).snapshots().map((doc) => doc.exists ? _fromDoc(doc) : null);

  @override
  Future<List<Uint8List>> loadPhotos(String adId) async {
    final snapshot = await _ads.doc(adId).collection('photos').get();
    final docs = snapshot.docs.toList()
      ..sort((a, b) => int.parse(a.id).compareTo(int.parse(b.id)));
    return [for (final doc in docs) (doc.data()['data'] as Blob).bytes];
  }

  @override
  Future<OwnerProfile> loadOwner(String ownerId) async {
    final user = await _db.collection('users').doc(ownerId).get();
    final count = await _ads.where('ownerId', isEqualTo: ownerId).count().get();
    return OwnerProfile(
      memberSince: (user.data()?['createdAt'] as Timestamp?)?.toDate(),
      adCount: count.count ?? 0,
    );
  }

  Future<Map<String, dynamic>> _fields(AdDraft draft, AppUser owner) async => {
    'ownerId': owner.id,
    'ownerName': owner.name,
    'title': draft.title.trim(),
    'category': draft.category,
    'description': draft.description.trim(),
    'location': draft.location.trim(),
    'price': draft.price.trim(),
    'cover': Blob(await compute(shrinkCover, draft.photos.first)),
    'photoCount': draft.photos.length,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  void _writePhotos(
    WriteBatch batch,
    DocumentReference<Map<String, dynamic>> ad,
    List<Uint8List> photos,
  ) {
    for (var i = 0; i < photos.length; i++) {
      batch.set(ad.collection('photos').doc('$i'), {'data': Blob(photos[i])});
    }
  }

  @override
  Future<String> create(AdDraft draft, AppUser owner) => _guard(() async {
    final ref = _ads.doc();
    final batch = _db.batch()
      ..set(ref, {
        ...await _fields(draft, owner),
        'createdAt': FieldValue.serverTimestamp(),
      });
    _writePhotos(batch, ref, draft.photos);
    await batch.commit();
    return ref.id;
  });

  @override
  Future<void> update(String id, AdDraft draft, AppUser owner) =>
      _guard(() async {
        final ref = _ads.doc(id);
        final batch = _db.batch()..update(ref, await _fields(draft, owner));
        _writePhotos(batch, ref, draft.photos);
        // Fazla kalan eski fotoğrafları temizle.
        for (var i = draft.photos.length; i < maxPhotos; i++) {
          batch.delete(ref.collection('photos').doc('$i'));
        }
        await batch.commit();
      });

  @override
  Future<void> delete(String id) => _guard(() async {
    final ref = _ads.doc(id);
    final batch = _db.batch();
    for (var i = 0; i < maxPhotos; i++) {
      batch.delete(ref.collection('photos').doc('$i'));
    }
    batch.delete(ref);
    await batch.commit();
  });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw AppException(
        e.code == 'permission-denied'
            ? 'Bu işlem için yetkiniz yok.'
            : 'Sunucuya ulaşılamadı. Tekrar deneyin.',
      );
    }
  }
}
