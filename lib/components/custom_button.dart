import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final Color buttonColor;
  final String text;
  final VoidCallback onTap;
  final double height;
  final double width;
  final double textSize;
  final Color textColor;

  const CustomButton({
    super.key,
    required this.buttonColor,
    required this.text,
    required this.onTap,
    this.height = 50,
    this.width = double.infinity,
    this.textSize = 18,
    this.textColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: textSize,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
