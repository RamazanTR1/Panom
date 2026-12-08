import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/ad.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';
import '../widgets/appearance_card.dart';
import '../widgets/common.dart';
import '../widgets/menu.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user, required this.onMyAds});

  final AppUser user;
  final VoidCallback onMyAds;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Stream<List<Ad>>? _ads;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ads ??= AppServices.of(context).ads.watchByOwner(widget.user.id);
  }

  void _openSettings() => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
  );

  Widget _stat(String value, String label) => Expanded(
    child: Column(
      children: [
        Text(value, style: AppText.screenTitle),
        const SizedBox(height: 2),
        Text(label, style: context.colors.caption),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const Text('Profil', style: AppText.screenTitle),
        const SizedBox(height: 16),
        Surface(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Avatar(initials: widget.user.initials, size: 80),
              const SizedBox(height: 14),
              Text(
                widget.user.name,
                textAlign: TextAlign.center,
                style: AppText.section,
              ),
              const SizedBox(height: 4),
              Text(widget.user.email, style: context.colors.bodySecondary),
              Divider(height: 32, color: context.colors.divider),
              Row(
                children: [
                  StreamBuilder<List<Ad>>(
                    stream: _ads,
                    builder: (context, snapshot) => _stat(
                      '${snapshot.data?.length ?? '–'}',
                      'Yayındaki ilan',
                    ),
                  ),
                  _stat(
                    '${widget.user.memberSince?.year ?? '–'}',
                    'Üyelik yılı',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _openSettings,
                  child: const Text('Profili Düzenle'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        MenuGroup(
          children: [
            MenuRow(
              icon: LucideIcons.clipboardList,
              label: 'İlanlarım',
              onTap: widget.onMyAds,
            ),
            MenuRow(
              icon: LucideIcons.settings,
              label: 'Hesap Ayarları',
              onTap: _openSettings,
            ),
          ],
        ),
        const SizedBox(height: 16),
        const AppearanceCard(),
        const SizedBox(height: 16),
        const LogoutButton(),
      ],
    ),
  );
}
