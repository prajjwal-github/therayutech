import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/doctor_profile/physio_profile/physio_profile_states.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';

/// Dashboard card that shows the doctor their currently-set availability with a
/// one-tap "Edit" into the schedule (CR #23 — doctors couldn't see/quick-edit
/// their availability). Loads the profile itself so it drops into the dashboard
/// as a single widget.
class DashboardAvailabilityCard extends StatelessWidget {
  const DashboardAvailabilityCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PhysioProfileBloc()..add(LoadPhysioProfile()),
      child: const _AvailabilityCardBody(),
    );
  }
}

class _AvailabilityCardBody extends StatelessWidget {
  const _AvailabilityCardBody();

  static const _dayShort = {
    'MONDAY': 'Mon', 'TUESDAY': 'Tue', 'WEDNESDAY': 'Wed', 'THURSDAY': 'Thu',
    'FRIDAY': 'Fri', 'SATURDAY': 'Sat', 'SUNDAY': 'Sun',
  };

  String _fmt(TimeOfDay? t) => t == null
      ? ''
      : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PhysioProfileBloc, PhysioProfileState>(
      builder: (context, state) {
        List<AvailableTimeSlot> slots = const [];
        if (state is PhysioProfileLoaded) {
          slots = state.profileData.availableTimeSlot ?? const [];
        }
        final loading = state is PhysioProfileLoading;
        final days = slots
            .map((s) => _dayShort[s.dayOfWeek?.toUpperCase()] ?? s.dayOfWeek ?? '')
            .where((d) => d.isNotEmpty)
            .toSet()
            .toList();
        final first = slots.isNotEmpty ? slots.first : null;
        final timeRange = first != null
            ? '${_fmt(first.startTime)} – ${_fmt(first.endTime)}'
            : '';

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: GestureDetector(
            // Tap the card to see the full weekly schedule in a popup (#4/#6).
            onTap: slots.isEmpty ? null : () => _showScheduleSheet(context, slots),
            child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF3FA5B1).withValues(alpha: 0.3)),
              boxShadow: const [
                BoxShadow(color: Color(0x110A3547), blurRadius: 12, offset: Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3FA5B1).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.event_available_outlined,
                      color: Color(0xFF3FA5B1)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Your Availability',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Color(0xFF0A3547))),
                      const SizedBox(height: 2),
                      Text(
                        loading
                            ? 'Loading…'
                            : slots.isEmpty
                                ? 'Not set yet — tap Edit to add your hours'
                                : '${days.join(', ')}${timeRange.isNotEmpty ? '  ·  $timeRange' : ''}',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: slots.isEmpty
                                ? const Color(0xFFB45309)
                                : const Color(0xFF6B7280)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  // 'doctor_profile' is registered on the ROOT navigator, not
                  // the per-tab one — without rootNavigator:true this button
                  // resolves to the tab navigator and silently does nothing.
                  // Argument 1 opens straight on the Schedule tab. On return,
                  // reload so the dashboard reflects newly-set availability
                  // without needing an app restart.
                  onPressed: () async {
                    await Navigator.of(context, rootNavigator: true)
                        .pushNamed('doctor_profile', arguments: 1);
                    if (context.mounted) {
                      context
                          .read<PhysioProfileBloc>()
                          .add(const LoadPhysioProfile());
                    }
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF3FA5B1),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: Text(slots.isEmpty ? 'Set' : 'Edit',
                      style: const TextStyle(
                          fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          ),
        );
      },
    );
  }

  void _showScheduleSheet(BuildContext context, List<AvailableTimeSlot> slots) {
    // Order slots Mon→Sun for a readable weekly view.
    const order = {
      'MONDAY': 0, 'TUESDAY': 1, 'WEDNESDAY': 2, 'THURSDAY': 3,
      'FRIDAY': 4, 'SATURDAY': 5, 'SUNDAY': 6,
    };
    final sorted = [...slots]..sort((a, b) =>
        (order[a.dayOfWeek?.toUpperCase()] ?? 9)
            .compareTo(order[b.dayOfWeek?.toUpperCase()] ?? 9));

    // Auto-derive the weekly holidays (off-days) from the selected availability:
    // any weekday NOT covered by a slot is a rest day. This keeps holidays in
    // sync with the days the doctor picked, with no separate save step.
    final workingDays = sorted
        .map((s) => s.dayOfWeek?.toUpperCase())
        .whereType<String>()
        .toSet();
    final offDays =
        order.keys.where((d) => !workingDays.contains(d)).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Your Weekly Schedule',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: Color(0xFF0A3547))),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _scheduleSection('Online', const Color(0xFF3FA5B1),
                        sorted.where((s) => s.addressId == null).toList()),
                    const SizedBox(height: 16),
                    _scheduleSection('In-person', const Color(0xFF7E57C2),
                        sorted.where((s) => s.addressId != null).toList()),
                    const SizedBox(height: 16),
                    // Holidays are auto-derived from the days NOT selected for
                    // availability (weekly rest days).
                    _holidaySection(offDays, slotsEmpty: sorted.isEmpty),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Renders the auto-derived weekly rest days. [offDays] holds day keys
  /// (e.g. 'SUNDAY') not covered by any availability slot.
  Widget _holidaySection(List<String> offDays, {required bool slotsEmpty}) {
    const color = Color(0xFFF59E0B);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            const Text('Holidays (weekly off)',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Color(0xFF0A3547))),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 14, top: 2, bottom: 2),
          child: slotsEmpty
              ? const Text('Not set yet',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: Color(0xFF939393)))
              : offDays.isEmpty
                  ? const Text('No weekly off — available all 7 days',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: Color(0xFF939393)))
                  : Text(
                      offDays.map((d) => _dayShort[d] ?? d).join(', '),
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFF0A3547))),
        ),
      ],
    );
  }

  Widget _scheduleSection(
      String label, Color color, List<AvailableTimeSlot> slots) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Color(0xFF0A3547))),
          ],
        ),
        const SizedBox(height: 6),
        if (slots.isEmpty)
          const Padding(
            padding: EdgeInsets.only(left: 14, top: 2, bottom: 2),
            child: Text('Not set yet',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFF939393))),
          )
        else
          ...slots.map((s) => Padding(
                padding: const EdgeInsets.only(left: 14, top: 4, bottom: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      child: Text(
                        _dayShort[s.dayOfWeek?.toUpperCase()] ??
                            s.dayOfWeek ?? '',
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Color(0xFF0A3547)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${_fmt(s.startTime)} – ${_fmt(s.endTime)}',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: Color(0xFF6B7280))),
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}
