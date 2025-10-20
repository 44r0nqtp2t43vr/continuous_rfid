import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  final double? width;
  final Function()? onPressed;
  final double? borderRadius;
  final String text;
  final double fontSize;

  const AppButton({super.key, this.width, this.onPressed, this.borderRadius, required this.text, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Colors.white,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}
