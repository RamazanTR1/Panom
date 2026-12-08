import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/app_services.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/menu.dart';
import 'doc_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _openDoc(BuildContext context, Doc doc) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => DocScreen(doc: doc)),
  );

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: context.colors.textSecondary,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final user = AppServices.of(context).auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          _heading(context, 'HESAP BİLGİLERİ'),
          MenuGroup(
            children: [
              MenuRow(
                icon: LucideIcons.user,
                label: 'Ad Soyad',
                value: user?.name,
              ),
              MenuRow(
                icon: LucideIcons.mail,
                label: 'E-posta',
                value: user?.email,
              ),
              MenuRow(
                icon: LucideIcons.lock,
                label: 'Şifre Değiştir',
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => const _PasswordSheet(),
                ),
              ),
            ],
          ),
          _heading(context, 'HAKKINDA'),
          MenuGroup(
            children: [
              MenuRow(
                icon: LucideIcons.shield,
                label: 'Gizlilik Politikası',
                onTap: () => _openDoc(context, Doc.privacy),
              ),
              MenuRow(
                icon: LucideIcons.fileText,
                label: 'Kullanım Koşulları',
                onTap: () => _openDoc(context, Doc.terms),
              ),
              const MenuRow(
                icon: LucideIcons.info,
                label: 'Uygulama Sürümü',
                value: '1.0.0',
              ),
            ],
          ),
          const SizedBox(height: 24),
          const LogoutButton(),
        ],
      ),
    );
  }
}

class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet();

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_current, _next, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = AppServices.of(context).auth;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await auth.changePassword(_current.text, _next.text);
      if (mounted) navigator.pop();
      showMessage(messenger, 'Şifreniz güncellendi.');
    } on AppException catch (e) {
      // Alt pencerenin arkasında kalacağı için hatayı burada gösteriyoruz.
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      24 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Şifre Değiştir', style: AppText.section),
          const SizedBox(height: 4),
          Text(
            'Yeni şifreniz en az 8 karakter olmalıdır.',
            style: context.colors.bodySecondary,
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _current,
            hint: 'Mevcut şifreniz',
            validator: (v) =>
                (v ?? '').isEmpty ? 'Mevcut şifrenizi girin.' : null,
          ),
          const SizedBox(height: 12),
          PasswordField(
            controller: _next,
            hint: 'Yeni şifre',
            validator: (v) => (v ?? '').length < 8
                ? 'Yeni şifre en az 8 karakter olmalı.'
                : Validators.newPassword(v),
          ),
          const SizedBox(height: 12),
          PasswordField(
            controller: _repeat,
            hint: 'Yeni şifre (tekrar)',
            validator: (v) =>
                v != _next.text ? 'Yeni şifreler eşleşmiyor.' : null,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          const SizedBox(height: 20),
          BusyButton(
            label: 'Şifreyi Güncelle',
            busy: _busy,
            onPressed: _submit,
          ),
        ],
      ),
    ),
  );
}
