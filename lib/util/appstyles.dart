import 'package:flutter/material.dart';
import 'package:zenverse/util/size_config.dart';

class Appstyles {
  static double _scaledFont(double base) {
    return SizeConfig.screenHeight > 0
        ? SizeConfig.getProportionateScreenHeight(base)
        : base;
  }

  static TextStyle get headingTextStyle => TextStyle(
    fontFamily: 'Mazaeni',
    fontSize: _scaledFont(26),
    color: Colors.lightGreenAccent,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: 0.2,
  );

  static TextStyle get titleTextStyle => TextStyle(
    fontFamily: 'Mazaeni',
    fontSize: _scaledFont(22),
    color: Colors.lightBlueAccent,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: 0.15,
  );

  static TextStyle get normalTextStyle => TextStyle(
    fontFamily: 'Mazaeni',
    fontSize: _scaledFont(18),
    color: Colors.lightBlueAccent,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.1,
  );

  static const mainColor = Colors.cyanAccent;

  // Common reusable colors
  static const Color mainBlue = Color(0xFF2196F3);
  static const Color mainGreen = Color(0xFF89FC03);
  static const Color lightGreen = Color(0xFFB2FFB2);
  static const Color lightBlue = Color(0xFFB2E0FF);

  // Common reusable gradients
  static const LinearGradient mainGradient = LinearGradient(
    colors: [lightBlue, lightGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Common reusable box shadow for glowing effect
  static List<BoxShadow> logoGlow = [
    BoxShadow(
      color: mainBlue.withOpacity(0.3),
      blurRadius: 30,
      spreadRadius: 5,
    ),
    BoxShadow(
      color: mainGreen.withOpacity(0.2),
      blurRadius: 60,
      spreadRadius: 10,
    ),
  ];
}