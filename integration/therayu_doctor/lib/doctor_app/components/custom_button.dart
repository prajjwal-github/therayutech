import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/colors.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final double width, height, fontSize, lineHeight, letterSpacing;
  final FontWeight fontWeight;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width =
        251, // Now it can be changed where custom button is used otherwise remain default as 251
    this.height =
        58, // Now it can be changed where custom button is used otherwise remain default as 58
    this.fontSize = 24,
    this.lineHeight = 21 / 24,
    this.letterSpacing = -0.32,
    this.fontWeight = FontWeight.w400,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    // Gradient colors
    final normalColor = const Color(buttonPrimary);
    final hoverStart = const Color(buttonHoverStart);
    final hoverEnd = const Color(buttonHoverEnd);

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: SizedBox(
        width: widget
            .width, // Now it can be changed where custom button is used otherwise remain default as 251
        height: widget
            .height, // Now it can be changed where custom button is used otherwise remain default as 58
        child: ElevatedButton(
          onPressed: widget.onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: EdgeInsets.zero,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutBack,
            decoration: BoxDecoration(
              gradient: isHovered
                  ? LinearGradient(
                      colors: [hoverStart, hoverEnd],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    )
                  : LinearGradient(colors: [normalColor, normalColor]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                widget.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: widget.fontWeight,
                  fontSize: widget.fontSize,
                  height: widget.lineHeight,
                  letterSpacing: widget.letterSpacing,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
