import 'package:flutter/material.dart';

/// 앱 색상 토큰. Figma PING KING 디자인에서 추출.
/// 하드코딩 금지 — 색상은 반드시 이 클래스를 통해 참조한다.
abstract final class AppColors {
  // Primary
  static const Color primary = Color(0xFF0C447C);
  static const Color primaryLight = Color(0xFF378ADD);
  static const Color primarySurface = Color(0xFFE5F1FB);

  // Text
  static const Color textPrimary = Color(0xFF1C1C1A);
  static const Color textSecondary = Color(0xFF878780);
  static const Color textTertiary = Color(0xFFA6A39E);

  // Surface / background
  static const Color background = Color(0xFFF8F7F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF1EFE8);
  static const Color surfaceAlt2 = Color(0xFFF0EDEB);
  static const Color border = Color(0xFFDEDEDE);

  // Warning / accent
  static const Color warning = Color(0xFFD85A30);
  static const Color warningSurface = Color(0xFFFAEEDA);
  static const Color warningText = Color(0xFF854F0B);

  // Success
  static const Color success = Color(0xFF1D9E75);
  static const Color successSurface = Color(0xFFEAF5EE);

  // Brand
  static const Color kakao = Color(0xFFFEE500);
  static const Color kakaoText = Color(0xE6000000); // black 87%
}
