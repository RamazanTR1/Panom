import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Seçilen görünüm; cihazda saklanır.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController([super.value = ThemeMode.system, this._prefs]);

  static const _key = 'themeMode';

  final SharedPreferences? _prefs;

  static Future<ThemeController> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    return ThemeController(
      ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system,
      prefs,
    );
  }

  Future<void> select(ThemeMode mode) async {
    value = mode;
    await _prefs?.setString(_key, mode.name);
  }
}
