import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/colors.dart';

class SlideToCallButton extends StatefulWidget {
  final Future<bool> Function() onConfirm;
  final DateTime appointmentTime;
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final double height;

  const SlideToCallButton({
    super.key,
    required this.onConfirm,
    required this.appointmentTime,
    this.text = 'Swipe to Call',
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.textColor = const Color(0xFF9E9E9E),
    this.icon = Icons.phone,
    this.height = 36,
  });

  @override
  State<SlideToCallButton> createState() => _SlideToCallButtonState();
}

class _SlideToCallButtonState extends State<SlideToCallButton>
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
    _resetAnimation =
        Tween<double>(begin: 0, end: 0).animate(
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

  void _onDragEnd(double maxDrag) async {
    if (_dragPosition >= maxDrag * 0.9 && !_isConfirmed) {
      setState(() {
        _isConfirmed = true;
        _dragPosition = maxDrag;
      });

      final success = await widget.onConfirm();

      if (!success) {
        _isConfirmed = false;

        _resetAnimation = Tween<double>(begin: maxDrag, end: 0).animate(
          CurvedAnimation(parent: _resetController, curve: Curves.easeOut),
        );

        _resetController.forward(from: 0);
      }
    } else if (!_isConfirmed) {
      _resetAnimation = Tween<double>(begin: _dragPosition, end: 0).animate(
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
              color:
                  widget.appointmentTime.difference(DateTime.now()).inMinutes >
                      5
                  ? const Color(secondaryColor)
                  : const Color(0xFFFFBB39),
            ),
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
                    color:
                        widget.appointmentTime
                                .difference(DateTime.now())
                                .inMinutes >
                            5
                        ? const Color(secondaryColor).withAlpha(75)
                        : const Color(0xFFFFBB39).withAlpha(75),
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
                      fontFamily: 'Poppins',
                      color: const Color(primaryColor),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0,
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
                      color:
                          widget.appointmentTime
                                  .difference(DateTime.now())
                                  .inMinutes >
                              5
                          ? const Color(primaryColor)
                          : const Color(0xFFFFBB39),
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
