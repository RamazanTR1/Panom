import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/ad.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import 'common.dart';

/// Fotoğraf baytlarını gösterir; yoksa yer tutucu çizer.
class AdImage extends StatelessWidget {
  const AdImage({super.key, required this.bytes});

  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: context.colors.skeleton,
      child: Center(
        child: Icon(
          LucideIcons.image,
          color: context.colors.disabled,
          size: 28,
        ),
      ),
    );
    final data = bytes;
    if (data == null) return placeholder;
    return Image.memory(
      data,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class Badge2 extends StatelessWidget {
  const Badge2({
    super.key,
    required this.label,
    this.background,
    this.foreground = AppColors.primaryBlue,
  });

  final String label;
  final Color? background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: background ?? context.colors.softBlue,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),
    ),
  );
}

class MetaLabel extends StatelessWidget {
  const MetaLabel({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: context.colors.textSecondary),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.colors.caption,
        ),
      ),
    ],
  );
}

/// Ana sayfa kartı.
class AdCard extends StatelessWidget {
  const AdCard({
    super.key,
    required this.ad,
    required this.mine,
    required this.onTap,
  });

  final Ad ad;
  final bool mine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Surface(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 184,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AdImage(bytes: ad.cover),
              Positioned(
                left: 12,
                top: 12,
                child: Badge2(
                  label: ad.category,
                  background: Colors.white,
                  foreground: AppColors.primaryNavy, // fotoğraf üstü
                ),
              ),
              if (mine)
                const Positioned(
                  right: 12,
                  top: 12,
                  child: Badge2(
                    label: 'İlanınız',
                    background: AppColors.primaryBlue,
                    foreground: Colors.white,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ad.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.cardTitle,
              ),
              const SizedBox(height: 6),
              Text(
                ad.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.colors.bodySecondary,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Flexible(
                    child: MetaLabel(
                      icon: LucideIcons.clock,
                      text: formatAdDate(ad.createdAt),
                    ),
                  ),
                  if (ad.location.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Flexible(
                      child: MetaLabel(
                        icon: LucideIcons.mapPin,
                        text: ad.location,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// "İlanlarım" kartı: sahibine özel düzenle/sil düğmeleri.
class MyAdCard extends StatelessWidget {
  const MyAdCard({
    super.key,
    required this.ad,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Ad ad;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Surface(
    onTap: onTap,
    padding: const EdgeInsets.all(12),
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.square(
                dimension: 88,
                child: AdImage(bytes: ad.cover),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ad.category,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ad.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitle,
                  ),
                  const SizedBox(height: 8),
                  MetaLabel(
                    icon: LucideIcons.clock,
                    text: formatAdDate(ad.createdAt),
                  ),
                ],
              ),
            ),
          ],
        ),
        Divider(height: 24, color: context.colors.divider),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.softBlue,
                  foregroundColor: AppColors.primaryBlue,
                  minimumSize: const Size(64, 44),
                ),
                onPressed: onEdit,
                icon: const Icon(LucideIcons.pencil, size: 16),
                label: const Text('Düzenle'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: context.colors.errorBorder),
                  minimumSize: const Size(64, 44),
                ),
                onPressed: onDelete,
                icon: const Icon(LucideIcons.trash2, size: 16),
                label: const Text('Sil'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Yükleniyor durumundaki iskelet kart.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.skeleton,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    return ExcludeSemantics(
      child: Surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 184,
              width: double.infinity,
              child: ColoredBox(color: context.colors.skeleton),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(220, 14),
                  const SizedBox(height: 10),
                  bar(280, 10),
                  const SizedBox(height: 10),
                  bar(120, 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
