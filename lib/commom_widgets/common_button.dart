import 'package:flutter/material.dart';
import 'package:zenverse/util/size_config.dart';

class CommonButton extends StatefulWidget {
  const CommonButton({
    super.key,
    required this.onTap,
    required this.title,
    required this.isLoading,
    this.backgroundColor,
  });

  final VoidCallback onTap;
  final String title;
  final bool isLoading;
  final Color? backgroundColor;

  @override
  State<CommonButton> createState() => _CommonButtonState();
}

class _CommonButtonState extends State<CommonButton> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.isLoading ? null : widget.onTap,
      child: Container(
        alignment: Alignment.center,
        height: SizeConfig.getProportionateScreenHeight(50),
        width: SizeConfig.getProportionateScreenWidth(200),
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? Colors.lightGreen,
          borderRadius: BorderRadius.circular(15),
        ),
        child: widget.isLoading
            ? const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              )
            : Text(
                widget.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: SizeConfig.getProportionateScreenWidth(18),
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}