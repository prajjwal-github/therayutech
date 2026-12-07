import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class SlideToConfirm extends StatefulWidget {
  final VoidCallback onConfirm;
  final String text;
  final Color backgroundColor;
  final Color sliderColor;
  final Color textColor;
  final IconData icon;
  final double height;

  const SlideToConfirm({
    super.key,
    required this.onConfirm,
    this.text = 'Slide to get in',
    this.backgroundColor = const Color(0xFFE0E0E0),
    this.sliderColor = const Color(0xFFFFA726),
    this.textColor = const Color(0xFF9E9E9E),
    this.icon = Icons.phone,
    this.height = 30,
  });

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm>
    with SingleTickerProviderStateMixin {
  double _dragPosition = 0;
  bool _isConfirmed = false;
  late AnimationController _resetController;
  late Animation<double> _resetAnimation;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _resetAnimation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOut),
    )..addListener(() {
      setState(() {
        _dragPosition = _resetAnimation.value;
      });
    });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (!_isConfirmed) {
      setState(() {
        _dragPosition = (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
      });
    }
  }

  void _onDragEnd(double maxDrag) {
    if (_dragPosition >= maxDrag * 0.9 && !_isConfirmed) {
      setState(() {
        _isConfirmed = true;
        _dragPosition = maxDrag;
      });
      widget.onConfirm();
    } else if (!_isConfirmed) {
      _resetAnimation = Tween<double>(
        begin: _dragPosition,
        end: 0,
      ).animate(
        CurvedAnimation(parent: _resetController, curve: Curves.easeOut),
      );
      _resetController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = constraints.maxWidth - widget.height - 2;
        final progress = _dragPosition / maxDrag;

        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(widget.height / 2),
            border: BoxBorder.all(
              color: const Color(0xFFFFBB39)
            )
          ),
          child: Stack(
            children: [
              // Progress indicator
              Positioned(
                left: 2,
                top: 2,
                bottom: 2,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  height: widget.height - 4,
                  width: _dragPosition + widget.height - 4,
                  decoration: BoxDecoration(
                    color: widget.sliderColor.withAlpha(75),
                    borderRadius: BorderRadius.circular(widget.height - 4),
                  ),
                ),
              ),
              // Text
              Center(
                child: Opacity(
                  opacity: 1 - progress,
                  child: Text(
                    widget.text,
                    style: TextStyle(
                      fontFamily: 'PoppinsRegular',
                      color:const Color(primaryColor),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0
                    ),
                  ),
                ),
              ),
              // Slider button
              Positioned(
                left: _dragPosition + 2,
                top: 2,
                bottom: 2,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) =>
                      _onDragUpdate(details, maxDrag),
                  onHorizontalDragEnd: (_) => _onDragEnd(maxDrag),
                  child: Container(
                    height: widget.height - 4,
                    width: widget.height - 4,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFFFBB39),
                          const Color(0xFFD48B00),
                        ]
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isConfirmed ? Icons.check : widget.icon,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}