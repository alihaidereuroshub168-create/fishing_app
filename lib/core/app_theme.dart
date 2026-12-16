import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// App theme built from the Figma / TRD design tokens.
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final TextTheme textTheme = const TextTheme().apply(
      fontFamily: 'Inter',
      bodyColor: AppColors.bodyText,
      displayColor: AppColors.bodyText,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.background,
      ),
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
    );
  }
}
