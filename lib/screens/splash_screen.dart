import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: AppColors.primaryNavy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PanoLogo(size: 88, inverted: true),
            SizedBox(height: 22),
            Text(
              'Panom',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Şehrin dijital ilan panosu',
              style: TextStyle(
                fontSize: 14,
                color: context.colors.softBlueBorder,
              ),
            ),
            SizedBox(height: 48),
            SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
