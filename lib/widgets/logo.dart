import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Panom logosu: lacivert zemin, hafif eğik not kâğıdı ve raptiye.
class PanoLogo extends StatelessWidget {
  const PanoLogo({super.key, this.size = 48, this.inverted = false});

  final double size;

  /// Açılış ekranındaki beyaz zeminli hali.
  final bool inverted;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: PanoLogoPainter(inverted: inverted),
    ),
  );
}

/// Hem uygulama içi logoyu hem de uygulama simgelerini çizer
/// (bkz. `tool/make_icons_test.dart`).
class PanoLogoPainter extends CustomPainter {
  const PanoLogoPainter({
    this.inverted = false,
    this.tile = true,
    this.mark = true,
    this.rounded = true,
  });

  final bool inverted;

  /// Zemin karesi çizilsin mi.
  final bool tile;

  /// Kâğıt ve raptiye çizilsin mi.
  final bool mark;

  /// Zemin köşeleri yuvarlatılsın mı (iOS simgesi düz ister).
  final bool rounded;

  @override
  void paint(Canvas canvas, Size size) {
    // Bütün ölçüler 100×100'lük bir tuvale göre.
    canvas.scale(size.width / 100);
    const bounds = Rect.fromLTWH(0, 0, 100, 100);

    if (tile) {
      final background = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: inverted
              ? const [Color(0xFFFFFFFF), Color(0xFFE8F0FF)]
              : const [Color(0xFF2B4BB8), AppColors.primaryNavy],
        ).createShader(bounds);
      canvas.drawRRect(
        RRect.fromRectAndRadius(bounds, Radius.circular(rounded ? 28 : 0)),
        background,
      );
    }
    if (!mark) return;

    // Hafif eğik not kâğıdı, sağ alt köşesi kıvrık.
    canvas.save();
    canvas.translate(50, 56);
    canvas.rotate(-0.14);
    canvas.translate(-26, -26);

    final paper = Path()
      ..moveTo(9, 0)
      ..lineTo(43, 0)
      ..quadraticBezierTo(52, 0, 52, 9)
      ..lineTo(52, 36)
      ..lineTo(36, 52)
      ..lineTo(9, 52)
      ..quadraticBezierTo(0, 52, 0, 43)
      ..lineTo(0, 9)
      ..quadraticBezierTo(0, 0, 9, 0)
      ..close();

    canvas.drawPath(
      paper.shift(const Offset(1.5, 4)),
      Paint()
        ..color = const Color(0x47000A2E)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      paper,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: inverted
              ? const [Color(0xFF3B82F6), Color(0xFF1D4ED8)]
              : const [Color(0xFFFFFFFF), Color(0xFFE6EEFF)],
        ).createShader(const Rect.fromLTWH(0, 0, 52, 52)),
    );

    // Kıvrılan köşe.
    final fold = Path()
      ..moveTo(52, 36)
      ..lineTo(40, 36)
      ..quadraticBezierTo(36, 36, 36, 40)
      ..lineTo(36, 52)
      ..close();
    canvas.drawPath(
      fold,
      Paint()
        ..color = inverted ? const Color(0xFF93C5FD) : const Color(0xFFA9C4F5),
    );

    // İlan satırları.
    void line(double y, double width, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(11, y, width, 5.5),
        const Radius.circular(2.75),
      ),
      Paint()..color = color,
    );
    line(20, 30, inverted ? const Color(0xF2FFFFFF) : AppColors.primaryBlue);
    line(31, 21, inverted ? const Color(0xA6FFFFFF) : const Color(0xFF93B4F0));
    canvas.restore();

    // Raptiye: gölge, halka, gövde ve ışık.
    const pin = Offset(47, 28);
    canvas.drawCircle(
      pin + const Offset(1.5, 3.5),
      10,
      Paint()
        ..color = const Color(0x52000A2E)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
    canvas.drawCircle(
      pin,
      11,
      Paint()..color = inverted ? Colors.white : AppColors.primaryNavy,
    );
    canvas.drawCircle(
      pin,
      8.5,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.4),
          radius: 0.95,
          colors: [Color(0xFFFFD58A), Color(0xFFF59E0B), Color(0xFFD9770A)],
          stops: [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: pin, radius: 8.5)),
    );
    canvas.drawCircle(
      pin + const Offset(-2.6, -2.8),
      2,
      Paint()..color = const Color(0xD9FFFFFF),
    );
  }

  @override
  bool shouldRepaint(PanoLogoPainter old) =>
      old.inverted != inverted ||
      old.tile != tile ||
      old.mark != mark ||
      old.rounded != rounded;
}
