import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'models/ad.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'services/ad_repository.dart';
import 'services/app_services.dart';
import 'services/auth_service.dart';
import 'services/theme_controller.dart';
import 'theme/app_theme.dart';

class PanoApp extends StatefulWidget {
  const PanoApp({
    super.key,
    required this.auth,
    required this.ads,
    required this.pickPhotos,
    this.themeController,
    this.splashDuration = const Duration(milliseconds: 2200),
  });

  final AuthService auth;
  final AdRepository ads;
  final PhotoPicker pickPhotos;
  final ThemeController? themeController;
  final Duration splashDuration;

  @override
  State<PanoApp> createState() => _PanoAppState();
}

class _PanoAppState extends State<PanoApp> {
  final _navigator = GlobalKey<NavigatorState>();
  late final Stream<AppUser?> _users = widget.auth.userChanges;
  StreamSubscription<AppUser?>? _subscription;
  Timer? _timer;
  late final _theme = widget.themeController ?? ThemeController();
  bool _splash = true;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _userId = widget.auth.currentUser?.id;
    _timer = Timer(widget.splashDuration, _endSplash);
    // Oturum kapanırsa (veya hesap değişirse) açık sayfaları kapat.
    _subscription = widget.auth.userChanges.listen((user) {
      if (_userId != null && user?.id != _userId) {
        _navigator.currentState?.popUntil((route) => route.isFirst);
      }
      _userId = user?.id;
    });
  }

  void _endSplash() {
    _timer?.cancel();
    if (mounted && _splash) setState(() => _splash = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  Widget _root() {
    if (_splash) {
      return GestureDetector(onTap: _endSplash, child: const SplashScreen());
    }
    return StreamBuilder<AppUser?>(
      stream: _users,
      initialData: widget.auth.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        return HomeShell(key: ValueKey(user.id), user: user);
      },
    );
  }

  /// Bütün ekranlarda üst boşluğa eklenen pay.
  static const _extraTop = 8.0;

  Widget _frame(BuildContext context, Widget? child) {
    final media = MediaQuery.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: MediaQuery(
        data: media.copyWith(
          padding: media.padding.copyWith(top: media.padding.top + _extraTop),
          viewPadding: media.viewPadding.copyWith(
            top: media.viewPadding.top + _extraTop,
          ),
        ),
        child: child!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AppServices(
    auth: widget.auth,
    ads: widget.ads,
    pickPhotos: widget.pickPhotos,
    theme: _theme,
    child: ValueListenableBuilder<ThemeMode>(
      valueListenable: _theme,
      builder: (context, mode, _) => MaterialApp(
        title: 'Panom',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigator,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: mode,
        builder: _frame,
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: _root(),
      ),
    ),
  );
}
