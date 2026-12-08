import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/ad.dart';
import '../services/app_services.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/ad_widgets.dart';
import '../widgets/common.dart';

/// Yeni ilan ([existing] boşsa) veya mevcut ilanı düzenleme formu.
class AdFormScreen extends StatefulWidget {
  const AdFormScreen({super.key, this.existing, this.onPublished});

  final Ad? existing;

  /// Yeni ilan yayınlanınca kimliğiyle çağrılır.
  final ValueChanged<String>? onPublished;

  @override
  State<AdFormScreen> createState() => _AdFormScreenState();
}

class _AdFormScreenState extends State<AdFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _description = TextEditingController(
    text: widget.existing?.description,
  );
  late final _price = TextEditingController(text: widget.existing?.price);
  late final _location = TextEditingController(text: widget.existing?.location);
  late String? _category = widget.existing?.category;

  List<Uint8List> _photos = [];
  bool _loadingPhotos = false;
  bool _photosFailed = false;
  bool _requested = false;
  bool _busy = false;
  String? _photoError;

  bool get _editing => widget.existing != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_editing && !_requested) {
      _requested = true;
      _loadPhotos();
    }
  }

  Future<void> _loadPhotos() async {
    setState(() {
      _loadingPhotos = true;
      _photosFailed = false;
    });
    try {
      final photos = await AppServices.of(context).ads
          .loadPhotos(widget.existing!.id);
      if (mounted) setState(() => _photos = photos);
    } on Exception {
      if (mounted) setState(() => _photosFailed = true);
    }
    if (mounted) setState(() => _loadingPhotos = false);
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _price, _location]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _addPhotos() async {
    final messenger = ScaffoldMessenger.of(context);
    final remaining = maxPhotos - _photos.length;
    if (remaining <= 0) {
      showMessage(
        messenger,
        'En fazla $maxPhotos fotoğraf ekleyebilirsiniz.',
        error: true,
      );
      return;
    }
    final source = await _chooseSource();
    if (source == null || !mounted) return;
    try {
      final picked = await AppServices.of(context)
          .pickPhotos(source, remaining);
      if (!mounted || picked.isEmpty) return;
      setState(() {
        _photos = [..._photos, ...picked.take(remaining)];
        _photoError = null;
      });
    } on PlatformException catch (e) {
      showMessage(
        messenger,
        e.code == 'camera_access_denied'
            ? 'Kamera izni kapalı. Telefon ayarlarından izin verin.'
            : source == PhotoSource.camera
            ? 'Kamera açılamadı.'
            : 'Fotoğraf okunamadı.',
        error: true,
      );
    } on Exception {
      showMessage(messenger, 'Fotoğraf okunamadı.', error: true);
    }
  }

  Future<PhotoSource?> _chooseSource() {
    FocusScope.of(context).unfocus();
    return showModalBottomSheet<PhotoSource>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Fotoğraf Ekle', style: AppText.section),
            ),
            ListTile(
              key: const Key('photo-camera'),
              leading: const Icon(LucideIcons.camera),
              title: const Text('Kamera ile çek'),
              onTap: () => Navigator.pop(context, PhotoSource.camera),
            ),
            ListTile(
              key: const Key('photo-gallery'),
              leading: const Icon(LucideIcons.images),
              title: const Text('Galeriden seç'),
              onTap: () => Navigator.pop(context, PhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCategory(FormFieldState<String> field) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Kategori Seçin', style: AppText.section),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in categories)
                    ListTile(
                      title: Text(c),
                      selected: c == _category,
                      selectedTileColor: context.colors.softBlue,
                      trailing: c == _category
                          ? const Icon(LucideIcons.check, size: 20)
                          : null,
                      onTap: () => Navigator.pop(context, c),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _category = picked);
    field.didChange(picked);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final fieldsOk = _form.currentState!.validate();
    setState(() {
      _photoError = _photos.isEmpty ? 'En az bir fotoğraf ekleyin.' : null;
    });
    if (!fieldsOk || _photos.isEmpty) return;

    final services = AppServices.of(context);
    final user = services.auth.currentUser;
    if (user == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final draft = AdDraft(
      title: _title.text,
      category: _category!,
      description: _description.text,
      price: _price.text,
      location: _location.text,
      photos: _photos,
    );

    setState(() => _busy = true);
    try {
      if (_editing) {
        await services.ads.update(widget.existing!.id, draft, user);
        showMessage(messenger, 'Değişiklikler kaydedildi.');
        if (mounted) navigator.pop();
      } else {
        final id = await services.ads.create(draft, user);
        showMessage(messenger, 'İlanınız yayınlandı.');
        widget.onPublished?.call(id);
      }
    } on AppException catch (e) {
      showMessage(messenger, e.message, error: true);
    } on FormatException catch (e) {
      showMessage(messenger, e.message, error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  Widget _photoSection() {
    final Widget content;
    if (_loadingPhotos) {
      content = const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (_photosFailed) {
      content = OutlinedButton.icon(
        onPressed: _loadPhotos,
        icon: const Icon(LucideIcons.refreshCw, size: 18),
        label: const Text('Fotoğraflar yüklenemedi, tekrar dene'),
      );
    } else if (_photos.isEmpty) {
      content = Material(
        color: context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: _photoError == null
                ? context.colors.disabled
                : AppColors.error,
            width: 1.5,
          ),
        ),
        child: InkWell(
          key: const Key('add-photo'),
          borderRadius: BorderRadius.circular(16),
          onTap: _addPhotos,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: context.colors.softBlue,
                  child: Icon(
                    LucideIcons.imagePlus,
                    color: AppColors.primaryBlue,
                  ),
                ),
                SizedBox(height: 12),
                Text('Fotoğraf eklemek için dokunun', style: AppText.label),
                SizedBox(height: 4),
                Text(
                  'JPG veya PNG, en fazla 8 fotoğraf. İlk fotoğraf '
                  'ilanınızın kapak görseli olur.',
                  textAlign: TextAlign.center,
                  style: context.colors.caption,
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      content = GridView.count(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final (i, photo) in _photos.indexed)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AdImage(bytes: photo),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: IconButton.filled(
                      tooltip: 'Fotoğrafı kaldır',
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xB30F172A),
                        minimumSize: const Size.square(30),
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(LucideIcons.x, size: 15),
                      onPressed: () =>
                          setState(() => _photos = [..._photos]..removeAt(i)),
                    ),
                  ),
                  if (i == 0)
                    const Positioned(
                      left: 6,
                      bottom: 6,
                      child: Badge2(
                        label: 'Kapak',
                        background: AppColors.primaryNavy,
                        foreground: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          if (_photos.length < maxPhotos)
            OutlinedButton(
              key: const Key('add-photo'),
              onPressed: _addPhotos,
              child: const Icon(LucideIcons.plus, semanticLabel: 'Ekle'),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Fotoğraflar *', style: AppText.label),
            Text(
              '${_photos.length} / $maxPhotos',
              style: context.colors.caption,
            ),
          ],
        ),
        const SizedBox(height: 8),
        content,
        if (_photoError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _photoError!,
              style: const TextStyle(fontSize: 12, color: AppColors.error),
            ),
          ),
      ],
    );
  }

  Widget _categoryField() => FormField<String>(
    initialValue: _category,
    validator: (_) => _category == null ? 'Bir kategori seçin.' : null,
    builder: (field) => InkWell(
      key: const Key('ad-category'),
      borderRadius: BorderRadius.circular(12),
      onTap: () => _pickCategory(field),
      child: InputDecorator(
        decoration: InputDecoration(
          prefixIcon: const Icon(LucideIcons.layoutGrid, size: 20),
          suffixIcon: const Icon(LucideIcons.chevronDown, size: 20),
          errorText: field.errorText,
        ),
        child: Text(
          _category ?? 'Kategori seçin',
          style: TextStyle(
            fontSize: 15,
            color: _category == null
                ? context.colors.disabled
                : context.colors.textPrimary,
          ),
        ),
      ),
    ),
  );

  Widget _submitButton() => BusyButton(
    key: const Key('ad-submit'),
    label: _editing ? 'Değişiklikleri Kaydet' : 'İlanı Yayınla',
    busyLabel: _editing ? 'Kaydediliyor…' : 'Yayınlanıyor…',
    busy: _busy,
    // Mevcut fotoğraflar yüklenmeden kaydetmek onları silerdi.
    onPressed: _loadingPhotos || _photosFailed ? () {} : _submit,
  );

  @override
  Widget build(BuildContext context) {
    final subtitle = _editing
        ? 'Değişiklikleriniz kaydedildiğinde ilanınız güncellenir.'
        : 'Net bir başlık ve iyi fotoğraflar ilanınızın daha çok '
              'görülmesini sağlar.';

    final form = Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_editing) ...[
              const Text('Yeni İlan Oluştur', style: AppText.screenTitle),
              const SizedBox(height: 6),
            ],
            Text(subtitle, style: context.colors.bodySecondary),
            const SizedBox(height: 20),
            _photoSection(),
            const SizedBox(height: 20),
            LabeledField(
              label: 'İlan Başlığı *',
              child: TextFormField(
                key: const Key('ad-title'),
                controller: _title,
                validator: Validators.title,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Örn. Az kullanılmış çalışma masası',
                  helperText: 'Kısa ve açıklayıcı olsun.',
                ),
              ),
            ),
            const SizedBox(height: 12),
            LabeledField(label: 'Kategori *', child: _categoryField()),
            const SizedBox(height: 20),
            LabeledField(
              label: 'Fiyat (isteğe bağlı)',
              child: TextFormField(
                key: const Key('ad-price'),
                controller: _price,
                maxLength: 30,
                decoration: const InputDecoration(
                  hintText: 'Örn. 4.500 TL',
                  counterText: '',
                  prefixIcon: Icon(LucideIcons.tag, size: 20),
                ),
              ),
            ),
            const SizedBox(height: 20),
            LabeledField(
              label: 'Konum (isteğe bağlı)',
              child: TextFormField(
                key: const Key('ad-location'),
                controller: _location,
                maxLength: 60,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Örn. Kadıköy, İstanbul',
                  counterText: '',
                  prefixIcon: Icon(LucideIcons.mapPin, size: 20),
                ),
              ),
            ),
            const SizedBox(height: 20),
            LabeledField(
              label: 'Açıklama *',
              child: TextFormField(
                key: const Key('ad-description'),
                controller: _description,
                validator: Validators.description,
                maxLength: 1000,
                minLines: 5,
                maxLines: 10,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText:
                      'Ürünün ya da hizmetin durumu, konumu ve önemli '
                      'detayları...',
                  hintMaxLines: 3,
                  helperText: 'Durum, konum ve önemli detayları ekleyin.',
                ),
              ),
            ),
            if (!_editing) ...[const SizedBox(height: 16), _submitButton()],
          ],
        ),
      ),
    );

    if (!_editing) return SafeArea(bottom: false, child: form);

    return Scaffold(
      appBar: AppBar(title: const Text('İlanı Düzenle')),
      body: form,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: _submitButton(),
      ),
    );
  }
}
