import 'package:material_ui/material_ui.dart';

/// Cute, lively orchard arcade visual palette and typography.
class AppColors {
  const AppColors._();

  // Orchard meadow & gingham background
  static const Color meadowLight = Color(0xFFF3FBE5);
  static const Color meadowStripe = Color(0xFFE4F4CB);
  static const Color meadowAccent = Color(0xFFD2ECAE);

  // Wooden/cream board tray
  static const Color boardSurface = Color(0xFFFFFDF7);
  static const Color boardBorder = Color(0xFF9CD45B);
  static const Color boardOuterRim = Color(0xFF77B438);
  static const Color boardGridLine = Color(0xFFF1F5E8);

  // Cute glossy apple palette
  static const Color appleRedLight = Color(0xFFFF6B6B);
  static const Color appleRed = Color(0xFFEE3B3B);
  static const Color appleRedDark = Color(0xFFC41E28);
  static const Color appleStem = Color(0xFF7B4A23);
  static const Color appleLeaf = Color(0xFF67C93A);
  static const Color appleLeafDark = Color(0xFF429E21);

  // Selection marquee feedback
  static const Color dragDefaultFill = Color(0x2E38BDF8);
  static const Color dragDefaultBorder = Color(0xFF0284C7);
  static const Color dragValidFill = Color(0x4034D399);
  static const Color dragValidBorder = Color(0xFF10B981);
  static const Color dragOverFill = Color(0x33FB7185);
  static const Color dragOverBorder = Color(0xFFE11D48);

  // Hint highlight
  static const Color hintFill = Color(0x38FBBF24);
  static const Color hintBorder = Color(0xFFF59E0B);

  // UI arcade accents
  static const Color primaryGreen = Color(0xFF5BC946);
  static const Color primaryGreenShadow = Color(0xFF3E9A2D);
  static const Color sunnyYellow = Color(0xFFFFCA3A);
  static const Color sunnyYellowShadow = Color(0xFFD99A14);
  static const Color coralRed = Color(0xFFFF595E);
  static const Color coralRedShadow = Color(0xFFCE343B);
  static const Color skyBlue = Color(0xFF3FA9F5);
  static const Color skyBlueShadow = Color(0xFF217BC0);
  static const Color berryPurple = Color(0xFF9B6BFF);
  static const Color berryPurpleShadow = Color(0xFF7244D8);

  // Text & surfaces
  static const Color textDark = Color(0xFF2D3A24);
  static const Color textMuted = Color(0xFF647558);
  static const Color cardCream = Color(0xFFFFFCF3);
  static const Color cardBorder = Color(0xFFE2EBC9);
}

class AppTheme {
  const AppTheme._();

  static ThemeData buildTheme() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        primary: AppColors.primaryGreen,
        secondary: AppColors.coralRed,
        surface: AppColors.cardCream,
      ),
      scaffoldBackgroundColor: AppColors.meadowLight,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textDark,
        displayColor: AppColors.textDark,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.cardCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.boardBorder, width: 3),
        ),
      ),
    );
  }
}
