import 'package:flutter/material.dart';

class CommonTextButton extends StatelessWidget {
  final String text;
  final Color color;
  final FontWeight? fontWeight;
  final VoidCallback onPressed;
  const CommonTextButton({
    super.key,
    required this.text,
    required this.color,
    this.fontWeight,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: fontWeight ?? FontWeight.w500,
        ),
      ),
    );
  }
}



