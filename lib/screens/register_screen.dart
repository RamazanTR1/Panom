import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../services/app_services.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'doc_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _terms = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateRepeat(String? value) {
    if ((value ?? '').isEmpty) return 'Şifrenizi tekrar girin.';
    if (value != _password.text) return 'Şifreler eşleşmiyor.';
    return null;
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = AppServices.of(context).auth;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await auth.register(_name.text, _email.text, _password.text);
      navigator.popUntil((route) => route.isFirst);
      showMessage(messenger, 'Hesabınız oluşturuldu. Hoş geldiniz!');
    } on AppException catch (e) {
      showMessage(messenger, e.message, error: true);
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openDoc(Doc doc) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => DocScreen(doc: doc)),
  );

  Widget _strength() {
    if (_password.text.isEmpty) return const SizedBox.shrink();
    final score = Validators.passwordScore(_password.text);
    final color = score <= 1
        ? AppColors.error
        : score == 2
        ? AppColors.warning
        : AppColors.success;
    final label = score <= 1
        ? 'Zayıf'
        : score == 2
        ? 'Orta'
        : 'Güçlü';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: Container(
                height: 4,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: i < score ? color : context.colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.surface,
    appBar: AppBar(backgroundColor: context.colors.surface),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Hesap Oluştur', style: AppText.display),
              const SizedBox(height: 8),
              Text(
                'Birkaç adımda üye olun, ilk ilanınızı hemen yayınlayın.',
                style: context.colors.bodySecondary,
              ),
              const SizedBox(height: 28),
              LabeledField(
                label: 'Ad Soyad',
                child: TextFormField(
                  key: const Key('register-name'),
                  controller: _name,
                  validator: Validators.name,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    hintText: 'Adınız ve soyadınız',
                    counterText: '',
                    prefixIcon: Icon(LucideIcons.user, size: 20),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'E-posta',
                child: TextFormField(
                  key: const Key('register-email'),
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
                  key: const Key('register-password'),
                  controller: _password,
                  hint: 'En az 8 karakter',
                  validator: Validators.newPassword,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              _strength(),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Şifre Tekrar',
                child: PasswordField(
                  key: const Key('register-repeat'),
                  controller: _repeat,
                  hint: 'Şifrenizi tekrar girin',
                  validator: _validateRepeat,
                ),
              ),
              const SizedBox(height: 8),
              FormField<bool>(
                validator: (_) => _terms
                    ? null
                    : 'Devam etmek için koşulları kabul etmelisiniz.',
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      key: const Key('register-terms'),
                      value: _terms,
                      onChanged: (value) {
                        setState(() => _terms = value ?? false);
                        field.didChange(_terms);
                      },
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'Kullanım Koşulları’nı ve Gizlilik Politikası’nı '
                        'okudum, kabul ediyorum.',
                        style: TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ),
                    Wrap(
                      children: [
                        TextButton(
                          onPressed: () => _openDoc(Doc.terms),
                          child: const Text('Kullanım Koşulları'),
                        ),
                        TextButton(
                          onPressed: () => _openDoc(Doc.privacy),
                          child: const Text('Gizlilik Politikası'),
                        ),
                      ],
                    ),
                    if (field.hasError)
                      Text(
                        field.errorText!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.error,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              BusyButton(label: 'Kayıt Ol', busy: _busy, onPressed: _submit),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Zaten hesabınız var mı?',
                    style: context.colors.bodySecondary,
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Giriş Yap'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
