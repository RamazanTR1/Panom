import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum Doc {
  privacy('Gizlilik Politikası', [
    (
      'Topladığımız bilgiler',
      'Hesabınızı oluştururken ad soyad ve e-posta adresinizi; ilan '
          'yayınlarken girdiğiniz başlık, açıklama ve fotoğrafları saklarız.',
    ),
    (
      'Bilgilerin kullanımı',
      'Bilgileriniz yalnızca hesabınızı yönetmek, ilanlarınızı yayınlamak ve '
          'platform güvenliğini sağlamak için kullanılır. Üçüncü taraflarla '
          'satılmaz.',
    ),
    (
      'Haklarınız',
      'Dilediğiniz zaman hesabınızı ve ilanlarınızı silebilir, verilerinizin '
          'bir kopyasını talep edebilirsiniz.',
    ),
  ]),
  terms('Kullanım Koşulları', [
    (
      'İlan sorumluluğu',
      'Yayınladığınız ilanların doğruluğundan siz sorumlusunuz. Yanıltıcı, '
          'yasa dışı veya başkasına ait içerik içeren ilanlar kaldırılır.',
    ),
    (
      'Düzenleme ve silme',
      'Her kullanıcı yalnızca kendi oluşturduğu ilanları düzenleyebilir ve '
          'silebilir.',
    ),
    (
      'Hesap güvenliği',
      'Şifrenizi kimseyle paylaşmayın. Hesabınızda şüpheli bir hareket fark '
          'ederseniz şifrenizi hemen değiştirin.',
    ),
  ]);

  const Doc(this.title, this.sections);

  final String title;
  final List<(String, String)> sections;
}

class DocScreen extends StatelessWidget {
  const DocScreen({super.key, required this.doc});

  final Doc doc;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(doc.title)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        Text('Son güncelleme: 1 Aralık 2026', style: context.colors.caption),
        for (final (heading, body) in doc.sections) ...[
          const SizedBox(height: 20),
          Text(heading, style: AppText.cardTitle),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              fontSize: 14,
              height: 1.65,
              color: context.colors.textBody,
            ),
          ),
        ],
      ],
    ),
  );
}
