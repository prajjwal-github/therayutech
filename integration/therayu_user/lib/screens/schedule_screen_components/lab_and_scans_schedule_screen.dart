import 'package:flutter/material.dart';
import 'package:therayu_user/components/cards/schedule_card.dart';
import 'package:therayu_user/components/loading_state/loading_reviews_state.dart';
import 'package:therayu_user/models/schedule_model.dart';

class LabAndScansScheduleScreen extends StatelessWidget {
  final List<ScheduleModel>? schedules;
  final bool isLoading;
  const LabAndScansScheduleScreen({super.key, this.schedules, this.isLoading = true});

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return LoadingReviewsState();
    }
    if (schedules == null || schedules!.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFF3E5F5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.biotech, color: Color(0xFFAB47BC), size: 38),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Lab Appointments',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A3547),
                fontFamily: 'PoppinsRegular',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your booked lab & scan appointments\nwill appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey, fontFamily: 'PoppinsRegular'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: schedules!.length,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      itemBuilder: (context, index) {
        return ScheduleCard(schedule: schedules![index]);
      },
    );
  }
}
