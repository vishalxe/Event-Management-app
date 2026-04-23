import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:zenverse/util/appstyles.dart';

class CommonTextField extends StatelessWidget {
  const CommonTextField({super.key, required this.hintText, required this.textInputType, this.obscureText, required this.controller, required Icon prefixIcon});

  final String hintText;
  final TextInputType textInputType;
  final bool? obscureText;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      
      keyboardType: textInputType,
      controller: controller,
      style: Appstyles.normalTextStyle.copyWith(
        color: Colors.blue, // Changed from Colors.lightGreenAccent to blue
      ),
        
        decoration: InputDecoration(
          hintText: hintText,
          
          hintStyle: Appstyles.normalTextStyle.copyWith( color: Colors.grey ,),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.lightGreen, width: 1.0),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.lightGreen, width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.lightGreen, width: 1.0),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20.0),
        ),
    
    );
  }
}