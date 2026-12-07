import 'package:flutter/material.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final double width, height, fontSize, lineHeight, letterSpacing;
  final FontWeight fontWeight;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = 251,
    this.height = 58,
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
    // ✅ SAFE COLORS (no dependency on constants)
    final Color normalColor = const Color(0xFF1C4F65);
    final Color hoverStart = const Color(0xFF3FA5B1);
    final Color hoverEnd = const Color(0xFF7CB342);

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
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
            curve: Curves.easeInOut,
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
