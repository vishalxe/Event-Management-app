
import 'package:flutter/material.dart';
import 'package:zenverse/util/appstyles.dart';

class CommonTitleText extends StatelessWidget {
  final String title;
  final Color color;
  final double fontSize;
  const CommonTitleText({
    super.key,
    required this.title,
    required this.color,
    this.fontSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: Appstyles.titleTextStyle.copyWith(
          fontSize: fontSize,
          color: color,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

