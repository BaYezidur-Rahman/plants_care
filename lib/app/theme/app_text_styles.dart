import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  static TextStyle displayLarge(BuildContext context) =>
      GoogleFonts.hindSiliguri(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AppColors.textPrimaryFor(context),
      );

  static TextStyle displayMedium(BuildContext context) =>
      GoogleFonts.hindSiliguri(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        height: 1.28,
        color: AppColors.textPrimaryFor(context),
      );

  static TextStyle titleLarge(BuildContext context) => GoogleFonts.hindSiliguri(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: AppColors.textPrimaryFor(context),
      );

  static TextStyle titleMedium(BuildContext context) =>
      GoogleFonts.hindSiliguri(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: AppColors.textPrimaryFor(context),
      );

  static TextStyle bodyLarge(BuildContext context) => GoogleFonts.hindSiliguri(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textPrimaryFor(context),
      );

  static TextStyle bodyMedium(BuildContext context) => GoogleFonts.hindSiliguri(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.textSecondaryFor(context),
      );

  static TextStyle labelSmall(BuildContext context) => GoogleFonts.hindSiliguri(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: AppColors.textHintFor(context),
      );
}
