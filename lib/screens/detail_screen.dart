import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/ad.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/ad_actions.dart';
import '../widgets/ad_widgets.dart';
import '../widgets/common.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.adId});

  final String adId;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Stream<Ad?>? _stream;
  Future<List<Uint8List>>? _photos;
  Future<OwnerProfile>? _owner;
  int _page = 0;
  DateTime? _photoStamp;
  bool _deleting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= AppServices.of(context).ads.watchAd(widget.adId);
  }

  /// İlan düzenlenince fotoğrafları yeniden yükler.
  void _syncPhotos(Ad ad) {
    final repository = AppServices.of(context).ads;
    _owner ??= repository.loadOwner(ad.ownerId);
    final stamp = ad.updatedAt;
    if (_photos == null || _photoStamp != stamp) {
      _photoStamp = stamp;
      _photos = repository.loadPhotos(ad.id);
      _page = 0;
    }
  }

  Future<void> _delete(Ad ad) async {
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context)!;
    setState(() => _deleting = true);
    final deleted = await confirmAndDeleteAd(context, ad);
    if (deleted) {
      if (route.isActive) navigator.removeRoute(route);
    } else if (mounted) {
      setState(() => _deleting = false);
    }
  }

  Future<void> _share(Ad ad) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(
        text: [
          ad.title,
          if (ad.price.isNotEmpty) ad.price,
          if (ad.location.isNotEmpty) ad.location,
          'Panom ilan no ${ad.number}',
        ].join('\n'),
      ),
    );
    showMessage(messenger, 'İlan bilgileri kopyalandı.');
  }

  Widget _gallery(Ad ad) => SizedBox(
    height: 380,
    child: FutureBuilder<List<Uint8List>>(
      future: _photos,
      builder: (context, snapshot) {
        final photos = snapshot.data ?? const <Uint8List>[];
        if (photos.isEmpty) return AdImage(bytes: ad.cover);
        return Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => AdImage(bytes: photos[i]),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 34,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < photos.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _page ? 18 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == _page ? Colors.white : Colors.white60,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              right: 16,
              bottom: 36,
              child: Badge2(
                label: '${_page + 1} / ${photos.length}',
                background: const Color(0x99000000),
                foreground: Colors.white,
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _infoTable(Ad ad) {
    final rows = [
      if (ad.price.isNotEmpty) ('Fiyat', ad.price),
      if (ad.location.isNotEmpty) ('Konum', ad.location),
      ('Kategori', ad.category),
      ('Yayın tarihi', formatAdDate(ad.createdAt)),
    ];
    return Surface(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, color: context.colors.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Text(row.$1, style: context.colors.bodySecondary),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      row.$2,
                      textAlign: TextAlign.right,
                      style: AppText.label,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _ownerCard(Ad ad, bool mine) => Surface(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        Avatar(initials: initialsOf(ad.ownerName), size: 52, filled: mine),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mine ? '${ad.ownerName} (Siz)' : ad.ownerName,
                style: AppText.cardTitle,
              ),
              FutureBuilder<OwnerProfile>(
                future: _owner,
                builder: (context, snapshot) {
                  final owner = snapshot.data;
                  if (owner == null) return const SizedBox(height: 16);
                  final since = owner.memberSince;
                  return Text(
                    [
                      if (since != null) formatMemberSince(since),
                      '${owner.adCount} ilan',
                    ].join(' · '),
                    style: context.colors.caption,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _body(Ad ad, bool mine) => ListView(
    padding: EdgeInsets.zero,
    children: [
      _gallery(ad),
      Container(
        transform: Matrix4.translationValues(0, -20, 0),
        decoration: BoxDecoration(
          color: context.colors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (mine) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.colors.softBlue,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.colors.softBlueBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.shieldCheck,
                      size: 22,
                      color: AppColors.primaryBlue,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bu ilan size ait', style: AppText.label),
                          Text(
                            'Yalnızca siz düzenleyebilir veya '
                            'silebilirsiniz.',
                            style: context.colors.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Badge2(label: ad.category),
                MetaLabel(
                  icon: LucideIcons.clock,
                  text: formatAdDate(ad.createdAt),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(ad.title, style: AppText.screenTitle),
            if (ad.location.isNotEmpty) ...[
              const SizedBox(height: 8),
              MetaLabel(icon: LucideIcons.mapPin, text: ad.location),
            ],
            if (ad.price.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                ad.price,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: context.colors.strong,
                ),
              ),
            ],
            Divider(height: 40, color: context.colors.border),
            const Text('Açıklama', style: AppText.section),
            const SizedBox(height: 10),
            Text(
              ad.description,
              style: TextStyle(
                fontSize: 14,
                height: 1.65,
                color: context.colors.textBody,
              ),
            ),
            const SizedBox(height: 24),
            const Text('İlan Bilgileri', style: AppText.section),
            const SizedBox(height: 12),
            _infoTable(ad),
            const SizedBox(height: 24),
            const Text('İlan Sahibi', style: AppText.section),
            const SizedBox(height: 12),
            _ownerCard(ad, mine),
            const SizedBox(height: 20),
            Text(
              'İlan No ${ad.number}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: context.colors.disabled),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _ownerBar(Ad ad) => Container(
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border(top: BorderSide(color: context.colors.border)),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Expanded(
            flex: 10,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: context.colors.errorBorder),
              ),
              onPressed: () => _delete(ad),
              icon: const Icon(LucideIcons.trash2, size: 18),
              label: const Text('İlanı Sil'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 13,
            child: FilledButton.icon(
              onPressed: () => openAdEditor(context, ad),
              icon: const Icon(LucideIcons.pencil, size: 18),
              label: const Text('İlanı Düzenle'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _circleButton(IconData icon, String tooltip, VoidCallback onTap) =>
      IconButton.filled(
        style: IconButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.ink,
        ),
        tooltip: tooltip,
        icon: Icon(icon, size: 20),
        onPressed: onTap,
      );

  @override
  Widget build(BuildContext context) => StreamBuilder<Ad?>(
    stream: _stream,
    builder: (context, snapshot) {
      final ad = snapshot.data;
      if (ad == null) {
        final waiting =
            _deleting || snapshot.connectionState == ConnectionState.waiting;
        return Scaffold(
          appBar: AppBar(),
          body: Center(
            child: snapshot.hasError || !waiting
                ? StateView(
                    icon: snapshot.hasError
                        ? LucideIcons.wifiOff
                        : LucideIcons.searchX,
                    isError: snapshot.hasError,
                    title: snapshot.hasError
                        ? 'İlan yüklenemedi'
                        : 'İlan bulunamadı',
                    message: snapshot.hasError
                        ? 'İnternet bağlantınızı kontrol edin.'
                        : 'Bu ilan yayından kaldırılmış olabilir.',
                  )
                : const CircularProgressIndicator(),
          ),
        );
      }
      _syncPhotos(ad);
      final mine = ad.ownerId == AppServices.of(context).auth.currentUser?.id;
      return Scaffold(
        body: Stack(
          children: [
            _body(ad, mine),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _circleButton(
                      LucideIcons.chevronLeft,
                      'Geri',
                      () => Navigator.pop(context),
                    ),
                    _circleButton(
                      LucideIcons.share,
                      'Paylaş',
                      () => _share(ad),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: mine ? _ownerBar(ad) : null,
      );
    },
  );
}
