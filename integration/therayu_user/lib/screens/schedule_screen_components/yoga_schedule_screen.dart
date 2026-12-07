import 'package:flutter/material.dart';
import 'package:therayu_user/models/schedule_model.dart';

class YogaScheduleScreen extends StatelessWidget {
  final List<ScheduleModel>? schedules;
  final bool isLoading;
  const YogaScheduleScreen({super.key, this.schedules, this.isLoading = true});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.self_improvement, color: Color(0xFF66BB6A), size: 38),
          ),
          const SizedBox(height: 20),
          const Text(
            'Coming Soon',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0A3547),
              fontFamily: 'PoppinsRegular',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Yoga sessions are on their way.\nStay tuned for updates!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey, fontFamily: 'PoppinsRegular'),
          ),
        ],
      ),
    );
  }
}
