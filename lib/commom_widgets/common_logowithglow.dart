import 'package:flutter/material.dart';

class CommonLogoWithGlow extends StatelessWidget {
  final String logoPath;
  final Color mainBlue;
  final Color mainGreen;
  const CommonLogoWithGlow({
    super.key,
    required this.logoPath,
    required this.mainBlue,
    required this.mainGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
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
        ],
      ),
      child: CircleAvatar(
        radius: 48,
        backgroundColor: Colors.white,
        child: Image.asset(
          logoPath,
          height: 250,
          width: 250,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
