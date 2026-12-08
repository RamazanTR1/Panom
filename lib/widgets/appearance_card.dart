import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../services/app_services.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Profildeki açık/koyu görünüm seçimi.
class AppearanceCard extends StatelessWidget {
  const AppearanceCard({super.key});

  static const _options = [
    (ThemeMode.system, LucideIcons.smartphone, 'Sistem'),
    (ThemeMode.light, LucideIcons.sun, 'Açık'),
    (ThemeMode.dark, LucideIcons.moon, 'Koyu'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = AppServices.of(context).theme;
    final colors = context.colors;
    return Surface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Görünüm', style: AppText.label),
          const SizedBox(height: 12),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: theme,
            builder: (context, selected, _) => Row(
              children: [
                for (final (mode, icon, label) in _options)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Semantics(
                        button: true,
                        selected: mode == selected,
                        child: Material(
                          color: mode == selected
                              ? colors.softBlue
                              : colors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: mode == selected
                                  ? AppColors.primaryBlue
                                  : colors.border,
                              width: mode == selected ? 1.5 : 1,
                            ),
                          ),
                          child: InkWell(
                            key: Key('theme-${mode.name}'),
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => theme.select(mode),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Column(
                                children: [
                                  Icon(
                                    icon,
                                    size: 20,
                                    color: mode == selected
                                        ? AppColors.primaryBlue
                                        : colors.textSecondary,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: mode == selected
                                          ? AppColors.primaryBlue
                                          : colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
