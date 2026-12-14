import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/responsive.dart';

/// The design's typefaces: Roboto for the UI, Nunito for the onboarding
/// headlines and Inter for the small auth links. Sizes and line heights are
/// the design's pixel values, scaled to the screen with `.sp`; [lineHeight]
/// is converted to Flutter's height multiplier, and left out it means the
/// font's "normal" line height.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle roboto(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.black,
    double? lineHeight,
    double? letterSpacing,
  }) {
    return GoogleFonts.roboto(
      fontSize: size.sp,
      fontWeight: weight,
      color: color,
      height: lineHeight == null ? null : lineHeight / size,
      letterSpacing: (letterSpacing ?? 0).sp,
    );
  }

  static TextStyle nunito(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.secondary,
    double? lineHeight,
  }) {
    return GoogleFonts.nunito(
      fontSize: size.sp,
      fontWeight: weight,
      color: color,
      height: lineHeight == null ? null : lineHeight / size,
      letterSpacing: 0,
    );
  }

  static TextStyle inter(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.black,
    double? lineHeight,
    double? letterSpacing,
  }) {
    return GoogleFonts.inter(
      fontSize: size.sp,
      fontWeight: weight,
      color: color,
      height: lineHeight == null ? null : lineHeight / size,
      letterSpacing: (letterSpacing ?? 0).sp,
    );
  }
}
