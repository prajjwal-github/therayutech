import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class InstructorCard extends StatelessWidget {
  final String name;
  final String imagePath;

  const InstructorCard({
    super.key,
    required this.name,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return const Color(primaryColor).withAlpha(20);
          }
          return null;
        }),
        onTap: () => Navigator.pushNamed(context, 'instructor_profile'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar with border
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(primaryColor).withAlpha(40),
                  ),
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundImage: AssetImage(imagePath),
                ),
              ),

              const SizedBox(height: 10),

              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  color: Color(primaryColor),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  letterSpacing: -0.32,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
