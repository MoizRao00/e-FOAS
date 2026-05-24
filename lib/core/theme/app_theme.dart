import 'package:fluent_ui/fluent_ui.dart';

class AppTheme {
  static const Color primaryBlue    = Color(0xFF1B4F72);
  static const Color darkBlue       = Color(0xFF0D2B3E);
  static const Color midBlue        = Color(0xFF2E86AB);
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark  = Color(0xFF1A1A1A);

  static final FluentThemeData light = FluentThemeData(
    brightness: Brightness.light,
    accentColor:  AccentColor('normal', const {
      'darkest' : Color(0xFF0D2B3E),
      'darker'  : Color(0xFF1A3A5C),
      'dark'    : Color(0xFF1B4F72),
      'normal'  : Color(0xFF2E86AB),
      'light'   : Color(0xFF5DADE2),
      'lighter' : Color(0xFF85C1E9),
      'lightest': Color(0xFFD6EAF8),
    }),
    scaffoldBackgroundColor: backgroundLight,
    fontFamily: 'GoogleSans',
  );

  static final FluentThemeData dark = FluentThemeData(
    brightness: Brightness.dark,
    accentColor:  AccentColor('normal', const {
      'darkest' : Color(0xFFD6EAF8),
      'darker'  : Color(0xFF85C1E9),
      'dark'    : Color(0xFF5DADE2),
      'normal'  : Color(0xFF2E86AB),
      'light'   : Color(0xFF1B4F72),
      'lighter' : Color(0xFF1A3A5C),
      'lightest': Color(0xFF0D2B3E),
    }),
    scaffoldBackgroundColor: backgroundDark,
    fontFamily: 'GoogleSans',
  );
}
