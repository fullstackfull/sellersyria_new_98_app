import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

TextStyle get titilliumRegular => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeDefault,
);


TextStyle get titilliumSemiBold => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontSize: Dimensions.fontSizeLarge,
  fontWeight: FontWeight.w500,
);

TextStyle get titilliumBold => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontSize: Dimensions.fontSizeDefault,
  fontWeight: FontWeight.w600,
);
TextStyle get titilliumItalic => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontSize: Dimensions.fontSizeDefault,
  fontStyle: FontStyle.italic,
);

TextStyle get robotoRegular => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeDefault,
);
TextStyle get robotoRegularMainHeadingAddProduct => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeDefault,
);

TextStyle get robotoRegularForAddProductHeading => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeSmall,
);

TextStyle get robotoTitleRegular => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeLarge,
);

TextStyle get robotoSmallTitleRegular => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeSmall,
);

TextStyle get robotoBold => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontSize: Dimensions.fontSizeDefault,
  fontWeight: FontWeight.w600,
);

TextStyle get robotoMedium => TextStyle(
  fontFamily: AuraType.family,
  fontFamilyFallback: AuraType.fallback,
  fontSize: Dimensions.fontSizeDefault,
  fontWeight: FontWeight.w500,
);


class ThemeShadow {
  static List<BoxShadow> getShadow(BuildContext context) => AuraLight.of(context).paneShadow;
}

/// Shimmer placeholder colours that follow the active brightness, replacing the
/// hardcoded light-grey pair that glowed white in dark mode.
class ShimmerColors {
  static Color base(BuildContext context) => AuraPalette.of(context).surfaceAlt;
  static Color highlight(BuildContext context) => AuraPalette.of(context).surface;
}
