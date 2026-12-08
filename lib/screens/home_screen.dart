import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/ad.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';
import '../widgets/ad_actions.dart';
import '../widgets/ad_widgets.dart';
import '../widgets/common.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.user,
    required this.onCreate,
    required this.onProfile,
  });

  final AppUser user;
  final VoidCallback onCreate;
  final VoidCallback onProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _all = 'Tümü';

  final _search = TextEditingController();
  String _category = _all;
  Stream<List<Ad>>? _stream;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= AppServices.of(context).ads.watchAll();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _retry() =>
      setState(() => _stream = AppServices.of(context).ads.watchAll());

  void _reset() => setState(() {
    _search.clear();
    _category = _all;
  });

  Widget _header() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Row(
          children: [
            const PanoLogo(size: 36),
            const SizedBox(width: 10),
            Text(
              'Panom',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: context.colors.strong,
              ),
            ),
            const Spacer(),
            Semantics(
              button: true,
              label: 'Profil',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.onProfile,
                child: Avatar(initials: widget.user.initials),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Text(
          'Merhaba, ${widget.user.name.split(' ').first}',
          style: AppText.display,
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(20, 6, 20, 16),
        child: Text(
          'Bugün ne arıyorsunuz?',
          style: context.colors.bodySecondary,
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: TextField(
          key: const Key('search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'İlanlarda ara...',
            prefixIcon: const Icon(LucideIcons.search, size: 20),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Temizle',
                    icon: const Icon(LucideIcons.circleX, size: 18),
                    onPressed: () => setState(_search.clear),
                  ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            for (final c in [_all, ...categories])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(c),
                  selected: _category == c,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _category = c),
                  shape: const StadiumBorder(),
                  selectedColor: context.colors.fill,
                  backgroundColor: context.colors.surface,
                  side: BorderSide(
                    color: _category == c
                        ? context.colors.fill
                        : context.colors.border,
                  ),
                  labelStyle: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _category == c
                        ? Colors.white
                        : context.colors.textPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: StreamBuilder<List<Ad>>(
      stream: _stream,
      builder: (context, snapshot) {
        final all = snapshot.data;
        final query = _search.text.trim();
        final list = [
          for (final ad in all ?? const <Ad>[])
            if ((_category == _all || ad.category == _category) &&
                ad.matches(query))
              ad,
        ];

        Widget? state;
        if (snapshot.hasError) {
          state = StateView(
            icon: LucideIcons.wifiOff,
            isError: true,
            title: 'İlanlar yüklenemedi',
            message:
                'Sunucuya şu anda ulaşılamıyor. İnternet '
                'bağlantınızı kontrol edip tekrar deneyin.',
            actionLabel: 'Tekrar Dene',
            onAction: _retry,
          );
        } else if (all != null && all.isEmpty) {
          state = StateView(
            icon: LucideIcons.inbox,
            title: 'Henüz yayında ilan yok',
            message:
                'İlk ilanı siz verin. Yeni ilanlar her zaman '
                'listenin en üstünde görünür.',
            actionLabel: 'İlan Oluştur',
            onAction: widget.onCreate,
          );
        } else if (all != null && list.isEmpty) {
          state = StateView(
            icon: LucideIcons.searchX,
            title: 'Sonuç bulunamadı',
            message: query.isEmpty
                ? '$_category kategorisinde şu anda ilan bulunmuyor.'
                : '“$query” için '
                      '${_category == _all ? '' : '$_category kategorisinde '}'
                      'eşleşen ilan yok. Farklı bir kelime deneyin.',
            actionLabel: 'Filtreleri Temizle',
            onAction: _reset,
          );
        }

        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(child: _header()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    const Text('Son İlanlar', style: AppText.section),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        all != null && state == null
                            ? '${list.length} ilan · en yeni önce'
                            : 'En yeni önce',
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                        style: context.colors.caption,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (state != null)
              SliverToBoxAdapter(child: state)
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                sliver: SliverList.separated(
                  itemCount: all == null ? 3 : list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, i) {
                    if (all == null) return const SkeletonCard();
                    final ad = list[i];
                    return AdCard(
                      key: ValueKey(ad.id),
                      ad: ad,
                      mine: ad.ownerId == widget.user.id,
                      onTap: () => openAdDetail(context, ad.id),
                    );
                  },
                ),
              ),
          ],
        );
      },
    ),
  );
}
