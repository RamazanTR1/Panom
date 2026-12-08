import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/app_services.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = AppServices.of(context).auth;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      // Başarılı girişte yönlendirmeyi kök widget yapar.
      await auth.signIn(_email.text, _password.text);
    } on AppException catch (e) {
      showMessage(messenger, e.message, error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _forgot() async {
    final auth = AppServices.of(context).auth;
    final messenger = ScaffoldMessenger.of(context);
    if (Validators.email(_email.text) != null) {
      showMessage(
        messenger,
        'Şifre sıfırlamak için e-posta adresinizi girin.',
        error: true,
      );
      return;
    }
    try {
      await auth.sendPasswordReset(_email.text);
      showMessage(
        messenger,
        'Şifre sıfırlama bağlantısı e-postanıza gönderildi.',
      );
    } on AppException catch (e) {
      showMessage(messenger, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.surface,
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: AutofillGroup(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(alignment: Alignment.centerLeft, child: PanoLogo()),
                const SizedBox(height: 32),
                const Text('Tekrar Hoş Geldiniz', style: AppText.display),
                const SizedBox(height: 8),
                Text(
                  'İlanlarınızı yönetmek ve yeni ilan vermek için '
                  'hesabınıza giriş yapın.',
                  style: context.colors.bodySecondary,
                ),
                const SizedBox(height: 32),
                LabeledField(
                  label: 'E-posta',
                  child: TextFormField(
                    key: const Key('login-email'),
                    controller: _email,
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      hintText: 'E-posta adresiniz',
                      prefixIcon: Icon(LucideIcons.mail, size: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                LabeledField(
                  label: 'Şifre',
                  child: PasswordField(
                    key: const Key('login-password'),
                    controller: _password,
                    hint: 'Şifreniz',
                    validator: Validators.loginPassword,
                    autofillHints: const [AutofillHints.password],
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _forgot,
                    child: const Text('Şifremi Unuttum'),
                  ),
                ),
                const SizedBox(height: 8),
                BusyButton(label: 'Giriş Yap', busy: _busy, onPressed: _submit),
                const SizedBox(height: 40),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Hesabınız yok mu?',
                      style: context.colors.bodySecondary,
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const RegisterScreen(),
                        ),
                      ),
                      child: const Text('Kayıt Ol'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
