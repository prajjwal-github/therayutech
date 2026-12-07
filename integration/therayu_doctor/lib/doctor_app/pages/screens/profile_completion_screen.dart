import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_states.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';

/// A completion checklist so a doctor who skipped the optional registration
/// steps can see, at a glance, what's still pending and finish it any time.
/// Mandatory sections come from the backend's `incompleteItems`; registration
/// and bank are shown as optional (needed before payouts / accepting bookings).
class ProfileCompletionScreen extends StatelessWidget {
  const ProfileCompletionScreen({super.key});

  static const _teal = Color(0xFF3FA5B1);
  static const _navy = Color(0xFF0A3547);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PhysioProfileBloc()..add(const LoadPhysioProfile()),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text('Complete Your Profile',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: _navy,
                  fontSize: 18)),
        ),
        body: BlocBuilder<PhysioProfileBloc, PhysioProfileState>(
          builder: (context, state) {
            if (state is PhysioProfileLoading || state is PhysioProfileInitial) {
              return const Center(child: CircularProgressIndicator(color: _teal));
            }
            final PhysioProfile? data =
                state is PhysioProfileLoaded ? state.profileData : null;
            final incomplete = data?.incompleteItems ?? const <String>[];

            // Mandatory sections (before the doctor can take bookings). "Done"
            // when the backend no longer lists them as incomplete.
            // `arg` jumps to the exact place: for update_doctor_profile it's
            // the step index (0-4); for doctor_profile it's the tab index
            // (1 = Schedule).
            final items = <_ChecklistItem>[
              _ChecklistItem('Profile photo',
                  done: !incomplete.contains('Profile photo'),
                  route: 'edit_profile'),
              _ChecklistItem('Professional details',
                  done: !incomplete.contains('Professional details'),
                  route: 'update_doctor_profile',
                  arg: 1),
              _ChecklistItem('Clinic / location',
                  done: !incomplete.contains('Clinic / location'),
                  route: 'update_doctor_profile',
                  arg: 2),
              _ChecklistItem('Availability schedule',
                  done: !incomplete.contains('Availability schedule'),
                  route: 'doctor_profile',
                  arg: 1),
              _ChecklistItem('Consultation fees',
                  done: !incomplete.contains('Consultation fees'),
                  route: 'doctor_profile',
                  arg: 1),
              // REQUIRED to go live: patients can't see or book a doctor with no
              // bank on file (the user side hides bank-less doctors), so this is
              // a mandatory essential, not an optional extra.
              _ChecklistItem('Bank account (to go live)',
                  done: (data?.accountHolder?.trim().isNotEmpty ?? false) ||
                      (data?.accountNumber?.trim().isNotEmpty ?? false),
                  route: 'update_doctor_profile',
                  arg: 4),
              // Optional — not blocking visibility, but flagged so it's easy to
              // finish for a more complete public profile.
              _ChecklistItem('Registration details',
                  done: (data?.registrationNumber?.trim().isNotEmpty ?? false),
                  route: 'update_doctor_profile',
                  arg: 3,
                  optional: true),
            ];

            final doneCount =
                items.where((i) => !i.optional && i.done).length;
            final mandatory = items.where((i) => !i.optional).length;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ProgressHeader(done: doneCount, total: mandatory),
                const SizedBox(height: 8),
                ...items.map((i) => _ChecklistTile(item: i)),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Bank details are required to go live — patients can only '
                    'find and book you once they\'re added. Registration details '
                    'are optional.',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Color(0xFF6F7482)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ChecklistItem {
  final String title;
  final bool done;
  final String route;
  final Object? arg;
  final bool optional;
  _ChecklistItem(this.title,
      {required this.done,
      required this.route,
      this.arg,
      this.optional = false});
}

class _ProgressHeader extends StatelessWidget {
  final int done;
  final int total;
  const _ProgressHeader({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : done / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$done of $total essentials complete',
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: ProfileCompletionScreen._navy)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            backgroundColor: const Color(0xFFE6F0F2),
            valueColor: const AlwaysStoppedAnimation(
                ProfileCompletionScreen._teal),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  final _ChecklistItem item;
  const _ChecklistTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final done = item.done;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE6F0F2)),
        boxShadow: const [
          BoxShadow(color: Color(0x0A0A3547), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: done ? const Color(0xFF1DB954) : const Color(0xFFB0B7BC),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(item.title,
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: ProfileCompletionScreen._navy)),
                ),
                if (item.optional) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('Optional',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            color: Color(0xFF6F7482))),
                  ),
                ],
              ],
            ),
          ),
          if (!done)
            TextButton(
              onPressed: () => Navigator.of(context, rootNavigator: true)
                  .pushNamed(item.route, arguments: item.arg),
              style: TextButton.styleFrom(
                  foregroundColor: ProfileCompletionScreen._teal,
                  padding: const EdgeInsets.symmetric(horizontal: 8)),
              child: const Text('Complete',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ),
        ],
      ),
    );
  }
}
