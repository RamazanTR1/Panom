import 'dart:async';
import 'dart:typed_data';

import 'package:panom/models/ad.dart';
import 'package:panom/services/ad_repository.dart';
import 'package:panom/services/auth_service.dart';

const elif = AppUser(id: 'elif', name: 'Elif Yılmaz', email: 'elif@ornek.co');

class FakeAuth implements AuthService {
  FakeAuth([this.currentUser]);

  final _changes = StreamController<AppUser?>.broadcast();
  String? signInError;

  @override
  AppUser? currentUser;

  @override
  Stream<AppUser?> get userChanges => _changes.stream;

  void _set(AppUser? user) {
    currentUser = user;
    _changes.add(user);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (signInError != null) throw AppException(signInError!);
    _set(elif);
  }

  @override
  Future<void> register(String name, String email, String password) async =>
      _set(AppUser(id: 'yeni', name: name, email: email));

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> changePassword(String current, String next) async {}

  @override
  Future<void> signOut() async => _set(null);
}

Ad fakeAd(
  String id, {
  String ownerId = 'elif',
  String ownerName = 'Elif Yılmaz',
  String? title,
  String category = 'Spor & Hobi',
  required DateTime createdAt,
}) => Ad(
  id: id,
  ownerId: ownerId,
  ownerName: ownerName,
  title: title ?? 'İlan $id',
  category: category,
  description: 'Bu ilanın en az yirmi karakterlik açıklaması.',
  createdAt: createdAt,
  photoCount: 1,
);

class FakeAds implements AdRepository {
  FakeAds([List<Ad> initial = const []]) : _ads = [...initial];

  final List<Ad> _ads;
  final _changes = StreamController<void>.broadcast();
  var _next = 0;

  List<Ad> get all =>
      [..._ads]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Stream<T> _watch<T>(T Function() read) => Stream.multi((out) {
    out.add(read());
    final sub = _changes.stream.listen((_) => out.add(read()));
    out.onCancel = sub.cancel;
  });

  @override
  Stream<List<Ad>> watchAll() => _watch(() => all);

  @override
  Stream<List<Ad>> watchByOwner(String ownerId) =>
      _watch(() => all.where((a) => a.ownerId == ownerId).toList());

  @override
  Stream<Ad?> watchAd(String id) =>
      _watch(() => _ads.where((a) => a.id == id).firstOrNull);

  @override
  Future<List<Uint8List>> loadPhotos(String adId) async => [];

  @override
  Future<OwnerProfile> loadOwner(String ownerId) async => OwnerProfile(
    memberSince: DateTime(2026, 3),
    adCount: all.where((a) => a.ownerId == ownerId).length,
  );

  Ad _build(String id, AdDraft draft, AppUser owner, DateTime createdAt) => Ad(
    id: id,
    ownerId: owner.id,
    ownerName: owner.name,
    title: draft.title,
    category: draft.category,
    description: draft.description,
    location: draft.location,
    price: draft.price,
    createdAt: createdAt,
    photoCount: draft.photos.length,
  );

  @override
  Future<String> create(AdDraft draft, AppUser owner) async {
    final id = 'yeni${_next++}';
    _ads.add(_build(id, draft, owner, DateTime.now()));
    _changes.add(null);
    return id;
  }

  @override
  Future<void> update(String id, AdDraft draft, AppUser owner) async {
    final i = _ads.indexWhere((a) => a.id == id);
    _ads[i] = _build(id, draft, owner, _ads[i].createdAt);
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _ads.removeWhere((a) => a.id == id);
    _changes.add(null);
  }
}
