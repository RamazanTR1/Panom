import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/ad.dart';
import '../theme/app_theme.dart';
import '../widgets/ad_actions.dart';
import 'ad_form_screen.dart';
import 'home_screen.dart';
import 'my_ads_screen.dart';
import 'profile_screen.dart';

/// Alt gezinme çubuğu olan ana iskelet.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});

  final AppUser user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _home = 0;
  static const _create = 1;
  static const _mine = 2;
  static const _profile = 3;

  int _index = _home;

  /// Yayınlama sonrası formu sıfırlamak için.
  int _formEpoch = 0;

  void _go(int index) => setState(() => _index = index);

  void _published(String adId) {
    setState(() {
      _index = _home;
      _formEpoch++;
    });
    openAdDetail(context, adId);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _index,
      children: [
        HomeScreen(
          user: widget.user,
          onCreate: () => _go(_create),
          onProfile: () => _go(_profile),
        ),
        AdFormScreen(key: ValueKey(_formEpoch), onPublished: _published),
        MyAdsScreen(user: widget.user, onCreate: () => _go(_create)),
        ProfileScreen(user: widget.user, onMyAds: () => _go(_mine)),
      ],
    ),
    floatingActionButton: _index == _home
        ? FloatingActionButton(
            key: const Key('home-add'),
            tooltip: 'İlan yayınla',
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            onPressed: () => _go(_create),
            child: const Icon(LucideIcons.plus, size: 28),
          )
        : null,
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: _go,
      destinations: const [
        NavigationDestination(
          icon: Icon(LucideIcons.house),
          label: 'Ana Sayfa',
        ),
        NavigationDestination(
          icon: Icon(LucideIcons.squarePlus),
          label: 'İlan Ekle',
        ),
        NavigationDestination(
          icon: Icon(LucideIcons.clipboardList),
          label: 'İlanlarım',
        ),
        NavigationDestination(icon: Icon(LucideIcons.user), label: 'Profil'),
      ],
    ),
  );
}
