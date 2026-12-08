import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/ad.dart';
import '../screens/ad_form_screen.dart';
import '../screens/detail_screen.dart';
import '../services/app_services.dart';
import '../services/auth_service.dart';
import 'common.dart';

void openAdDetail(BuildContext context, String adId) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => DetailScreen(adId: adId)),
  );
}

void openAdEditor(BuildContext context, Ad ad) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => AdFormScreen(existing: ad)),
  );
}

/// Onay alıp ilanı siler. Silindiyse `true` döner.
Future<bool> confirmAndDeleteAd(BuildContext context, Ad ad) async {
  final repository = AppServices.of(context).ads;
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await confirmDestructive(
    context,
    icon: LucideIcons.trash2,
    title: 'İlanı silmek istiyor musunuz?',
    message: '“${ad.title}” kalıcı olarak silinecek. Bu işlem geri alınamaz.',
    confirmLabel: 'Evet, Sil',
  );
  if (!confirmed) return false;
  try {
    await repository.delete(ad.id);
    showMessage(messenger, 'İlan silindi.');
    return true;
  } on AppException catch (e) {
    showMessage(messenger, e.message, error: true);
    return false;
  }
}
