import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/ad.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';
import '../widgets/ad_actions.dart';
import '../widgets/ad_widgets.dart';
import '../widgets/common.dart';

class MyAdsScreen extends StatefulWidget {
  const MyAdsScreen({super.key, required this.user, required this.onCreate});

  final AppUser user;
  final VoidCallback onCreate;

  @override
  State<MyAdsScreen> createState() => _MyAdsScreenState();
}

class _MyAdsScreenState extends State<MyAdsScreen> {
  Stream<List<Ad>>? _stream;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= AppServices.of(context).ads.watchByOwner(widget.user.id);
  }

  void _retry() => setState(
    () => _stream = AppServices.of(context).ads.watchByOwner(widget.user.id),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: StreamBuilder<List<Ad>>(
      stream: _stream,
      builder: (context, snapshot) {
        final ads = snapshot.data;
        final Widget body;
        if (snapshot.hasError) {
          body = SingleChildScrollView(
            child: StateView(
              icon: LucideIcons.wifiOff,
              isError: true,
              title: 'İlanlar yüklenemedi',
              message: 'İnternet bağlantınızı kontrol edip tekrar deneyin.',
              actionLabel: 'Tekrar Dene',
              onAction: _retry,
            ),
          );
        } else if (ads == null) {
          body = const Center(child: CircularProgressIndicator());
        } else if (ads.isEmpty) {
          body = Center(
            child: SingleChildScrollView(
              child: StateView(
                icon: LucideIcons.clipboardList,
                title: 'Henüz ilanınız bulunmuyor.',
                message:
                    'Satmak, kiralamak ya da duyurmak istediğiniz her '
                    'şeyi birkaç adımda yayınlayabilirsiniz.',
                actionLabel: 'Yeni İlan Oluştur',
                onAction: widget.onCreate,
              ),
            ),
          );
        } else {
          body = ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: ads.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final ad = ads[i];
              return MyAdCard(
                key: ValueKey(ad.id),
                ad: ad,
                onTap: () => openAdDetail(context, ad.id),
                onEdit: () => openAdEditor(context, ad),
                onDelete: () => confirmAndDeleteAd(context, ad),
              );
            },
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('İlanlarım', style: AppText.screenTitle),
                        if (ads != null)
                          Text(
                            ads.isEmpty
                                ? 'Yayında ilanınız yok'
                                : '${ads.length} ilan yayında',
                            style: context.colors.bodySecondary,
                          ),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Yeni ilan',
                    icon: const Icon(LucideIcons.plus, size: 22),
                    onPressed: widget.onCreate,
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        );
      },
    ),
  );
}
