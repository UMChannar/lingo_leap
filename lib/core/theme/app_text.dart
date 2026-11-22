import 'package:flutter/material.dart';

abstract final class AppText {
  static const String heading = 'Fredoka';
  static const String body = 'Nunito';

  static TextTheme textTheme(Color onSurface) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: heading,
        fontWeight: FontWeight.w700,
        fontSize: 44,
        color: onSurface,
      ),
      displayMedium: TextStyle(
        fontFamily: heading,
        fontWeight: FontWeight.w700,
        fontSize: 40,
        height: 1.1,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontFamily: heading,
        fontWeight: FontWeight.w600,
        fontSize: 28,
        height: 1.2,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontFamily: heading,
        fontWeight: FontWeight.w600,
        fontSize: 24,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: body,
        fontWeight: FontWeight.w800,
        fontSize: 20,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: body,
        fontWeight: FontWeight.w800,
        fontSize: 18,
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontFamily: heading,
        fontWeight: FontWeight.w600,
        fontSize: 17,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: body,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.5,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: body,
        fontWeight: FontWeight.w700,
        fontSize: 15,
        height: 1.4,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontFamily: body,
        fontWeight: FontWeight.w800,
        fontSize: 14,
        color: onSurface,
      ),
      labelLarge: TextStyle(
        fontFamily: heading,
        fontWeight: FontWeight.w600,
        fontSize: 17,
        letterSpacing: 0.68,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontFamily: body,
        fontWeight: FontWeight.w800,
        fontSize: 13,
        color: onSurface,
      ),
      labelSmall: TextStyle(
        fontFamily: body,
        fontWeight: FontWeight.w800,
        fontSize: 12,
        letterSpacing: 1.2,
        color: onSurface,
      ),
    );
  }
}
