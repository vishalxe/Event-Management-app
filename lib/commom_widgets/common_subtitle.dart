import 'package:flutter/material.dart';
import 'package:zenverse/util/appstyles.dart';

class CommonSubtitleText extends StatelessWidget {
  final String subtitle;
  final Color color;
  final double fontSize;
  const CommonSubtitleText({
    super.key,
    required this.subtitle,
    required this.color,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        subtitle,
        style: Appstyles.normalTextStyle.copyWith(
          fontSize: fontSize,
          color: color,
        ),
      ),
    );
  }
}

