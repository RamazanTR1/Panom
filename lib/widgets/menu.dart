import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/app_services.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Ayraçlı satırlardan oluşan menü kartı.
class MenuGroup extends StatelessWidget {
  const MenuGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Surface(
    child: Column(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) Divider(height: 1, color: context.colors.divider),
          child,
        ],
      ],
    ),
  );
}

class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, size: 20, color: context.colors.textSecondary),
    title: Text(label, style: const TextStyle(fontSize: 15)),
    subtitle: value == null
        ? null
        : Text(value!, style: context.colors.caption),
    trailing: onTap == null
        ? null
        : Icon(
            LucideIcons.chevronRight,
            size: 18,
            color: context.colors.disabled,
          ),
    onTap: onTap,
  );
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  Future<void> _logout(BuildContext context) async {
    final auth = AppServices.of(context).auth;
    final navigator = Navigator.of(context);
    final confirmed = await confirmDestructive(
      context,
      icon: LucideIcons.logOut,
      title: 'Çıkış yapmak istiyor musunuz?',
      message:
          'Tekrar ilan vermek veya ilanlarınızı yönetmek için yeniden '
          'giriş yapmanız gerekecek.',
      confirmLabel: 'Çıkış Yap',
    );
    if (!confirmed) return;
    navigator.popUntil((route) => route.isFirst);
    await auth.signOut();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.error,
        side: BorderSide(color: context.colors.errorBorder),
      ),
      onPressed: () => _logout(context),
      icon: const Icon(LucideIcons.logOut, size: 18),
      label: const Text('Çıkış Yap'),
    ),
  );
}
