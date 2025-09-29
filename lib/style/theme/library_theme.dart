import 'package:flutter/material.dart';
import 'package:library_mobile/style/library_colors.dart';
import 'package:library_mobile/style/typography/library_text_style.dart';

class LibraryTheme {
  static TextTheme get _textTheme {
    return TextTheme(
      displayLarge: LibraryTextStyle.displayLarge,
      displayMedium: LibraryTextStyle.displayMedium,
      displaySmall: LibraryTextStyle.displaySmall,
      headlineLarge: LibraryTextStyle.headlineLarge,
      headlineMedium: LibraryTextStyle.headlineMedium,
      headlineSmall: LibraryTextStyle.headlineSmall,
      titleLarge: LibraryTextStyle.titleLarge,
      titleMedium: LibraryTextStyle.titleMedium,
      titleSmall: LibraryTextStyle.titleSmall,
      bodyLarge: LibraryTextStyle.bodyLargeBold,
      bodyMedium: LibraryTextStyle.bodyLargeMedium,
      bodySmall: LibraryTextStyle.bodyLargeRegular,
      labelLarge: LibraryTextStyle.labelLarge,
      labelMedium: LibraryTextStyle.labelMedium,
    );
  }

  static AppBarTheme get _appBarTheme {
    return AppBarTheme(
      toolbarTextStyle: _textTheme.titleLarge,
      shape: const BeveledRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(5),
          bottomRight: Radius.circular(5),
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      colorSchemeSeed: LibraryColors.green.color,
      brightness: Brightness.light,
      textTheme: _textTheme,
      useMaterial3: true,
      appBarTheme: _appBarTheme,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      colorSchemeSeed: LibraryColors.green.color,
      brightness: Brightness.dark,
      textTheme: _textTheme,
      useMaterial3: true,
      appBarTheme: _appBarTheme,
    );
  }
}
