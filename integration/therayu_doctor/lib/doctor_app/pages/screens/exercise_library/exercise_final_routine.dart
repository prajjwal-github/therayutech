import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_state.dart';
import 'package:therayu_doctor/doctor_app/components/exercise_library/custom_form_field.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';
import 'package:therayu_doctor/services/assign_exercise_service.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/utils/images.dart';

class ExerciseFinalRoutine extends StatefulWidget {
  final int? appointmentId;
  /// Assessment this routine was created from (e.g. "Clinical Assessment"),
  /// used to auto-name the plan "{type} – {date}".
  final String? assessmentType;

  const ExerciseFinalRoutine({super.key, this.appointmentId, this.assessmentType});

  @override
  State<ExerciseFinalRoutine> createState() => _ExerciseFinalRoutineState();
}

/// One editable weekly session row on the routine form.
class _SessionForm {
  final week = TextEditingController();
  final focus = TextEditingController();
  final exercises = TextEditingController();
  final duration = TextEditingController();
  final progress = TextEditingController();

  void dispose() {
    for (final c in [week, focus, exercises, duration, progress]) {
      c.dispose();
    }
  }
}

class _ExerciseFinalRoutineState extends State<ExerciseFinalRoutine> {
  final _frequencyData = ["Daily", "Weekly", "Monthly", "Yearly"];
  final _durationCtrl = TextEditingController();
  final _contraindicationsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  /// Optional weekly session breakdown (Figma "Treatment Sessions").
  final List<_SessionForm> _sessions = [];

  /// Plan name = "{assessment type} – {today}", editable by the doctor.
  late final TextEditingController _planNameCtrl = TextEditingController(
    text: widget.assessmentType != null
        ? '${widget.assessmentType} – ${_todayLabel()}'
        : '',
  );

  static String _todayLabel() {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    final n = DateTime.now();
    return '${n.day} ${months[n.month - 1]}';
  }

  String? _selectedFrequency;
  bool _isLoading = false;
  // Set when the doctor picks a patient from the standalone flow.
  int? _pickedAppointmentId;

  /// Lets the doctor choose which patient to assign this routine to (used when
  /// the exercise library was opened standalone, with no appointment context).
  /// Returns the chosen appointment id, or null if cancelled.
  Future<int?> _pickPatient(BuildContext context) async {
    List<Appointment> appts;
    try {
      appts = await DoctorServices().fetchAllAppointments();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not load patients. Please try again.')));
      }
      return null;
    }
    if (appts.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No patients yet — assign from an appointment.')));
      }
      return null;
    }
    // Keep the latest appointment per patient for a clean, de-duplicated list.
    final Map<int, Appointment> byPatient = {};
    for (final a in appts) {
      final existing = byPatient[a.patientId];
      if (existing == null ||
          a.appointmentDateTime.isAfter(existing.appointmentDateTime)) {
        byPatient[a.patientId] = a;
      }
    }
    final patients = byPatient.values.toList()
      ..sort((a, b) => a.patientName.compareTo(b.patientName));
    if (!mounted) return null;
    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Assign to patient',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: Color(0xFF0A3547))),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: patients.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final a = patients[i];
                  return ListTile(
                    leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE6F0F2),
                        child: Icon(Icons.person, color: Color(0xFF3FA5B1))),
                    title: Text(a.patientName,
                        style: const TextStyle(
                            fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                    onTap: () => Navigator.pop(ctx, a.id),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _planNameCtrl.dispose();
    _durationCtrl.dispose();
    _contraindicationsCtrl.dispose();
    _notesCtrl.dispose();
    for (final s in _sessions) {
      s.dispose();
    }
    super.dispose();
  }

  /// Optional weekly session breakdown the patient sees under "Treatment
  /// Sessions". Each row maps to one week block.
  Widget _buildSessionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Treatment Sessions (optional)",
              style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  fontFamily: "Poppins",
                  color: Color(0xfb646464)),
            ),
            TextButton.icon(
              onPressed: () =>
                  setState(() => _sessions.add(_SessionForm())),
              icon: const Icon(Icons.add, size: 18, color: Color(0xFF3FA5B1)),
              label: const Text("Add week",
                  style: TextStyle(color: Color(0xFF3FA5B1))),
            ),
          ],
        ),
        for (int i = 0; i < _sessions.length; i++) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x338D7575)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Week ${i + 1}",
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontFamily: "Poppins",
                            color: Color(0xfb0A3547))),
                    IconButton(
                      onPressed: () => setState(() {
                        _sessions[i].dispose();
                        _sessions.removeAt(i);
                      }),
                      icon: const Icon(Icons.delete_outline,
                          size: 20, color: Colors.red),
                    ),
                  ],
                ),
                CustomFormField(
                  label: "Week Label",
                  hint: "e.g. Week 1-2",
                  controller: _sessions[i].week,
                ),
                const SizedBox(height: 10),
                CustomFormField(
                  label: "Focus Area",
                  hint: "e.g. Mobility",
                  controller: _sessions[i].focus,
                ),
                const SizedBox(height: 10),
                CustomFormField(
                  label: "Key Exercises",
                  hint: "e.g. Cat-Cow, Pelvic Tilt",
                  controller: _sessions[i].exercises,
                ),
                const SizedBox(height: 10),
                CustomFormField(
                  label: "Duration (mins/day)",
                  hint: "e.g. 20",
                  controller: _sessions[i].duration,
                ),
                const SizedBox(height: 10),
                CustomFormField(
                  label: "Progress (%)",
                  hint: "0 - 100",
                  controller: _sessions[i].progress,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _assign(BuildContext context, ExerciseLibraryState state) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);

    // Resolve which appointment/patient this routine is for. When opened from a
    // patient's appointment it's already known; when opened standalone, let the
    // doctor pick a patient instead of dead-ending.
    int? effectiveId = widget.appointmentId ?? _pickedAppointmentId;
    if (effectiveId == null) {
      effectiveId = await _pickPatient(context);
      if (effectiveId == null) return; // doctor cancelled the picker
      _pickedAppointmentId = effectiveId;
    }

    final exerciseIds = state.selectedExercises.map((e) => e.id).toList();
    if (exerciseIds.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Please select at least one exercise')),
      );
      return;
    }

    final durationWeeks = int.tryParse(_durationCtrl.text.trim());
    final contraindications = _contraindicationsCtrl.text.trim();
    final notes = _notesCtrl.text.trim();

    // Collect weekly sessions the doctor filled in — a row counts only if it
    // has at least a week label or a focus area.
    final sessions = <Map<String, dynamic>>[];
    for (final s in _sessions) {
      final week = s.week.text.trim();
      final focus = s.focus.text.trim();
      final ex = s.exercises.text.trim();
      final dur = int.tryParse(s.duration.text.trim());
      final prog = int.tryParse(s.progress.text.trim());
      if (week.isEmpty && focus.isEmpty && ex.isEmpty) continue;
      sessions.add({
        if (week.isNotEmpty) 'weekLabel': week,
        if (focus.isNotEmpty) 'focusArea': focus,
        if (ex.isNotEmpty) 'keyExercises': ex,
        if (dur != null) 'durationMins': dur,
        if (prog != null) 'progressPercent': prog.clamp(0, 100),
      });
    }

    setState(() => _isLoading = true);
    try {
      final planName = _planNameCtrl.text.trim();
      await AssignExerciseService().assignTreatmentPlan(
        appointmentId: effectiveId,
        exerciseIds: exerciseIds,
        planName: planName.isEmpty ? null : planName,
        durationWeeks: durationWeeks,
        frequency: _selectedFrequency,
        contraindications: contraindications.isEmpty ? null : contraindications,
        notes: notes.isEmpty ? null : notes,
        sessions: sessions,
      );
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Treatment plan assigned successfully')),
        );
        navigator.pop();
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text("Couldn't assign the exercise routine. Please try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Final Routine",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(0xfb0A3547),
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromRadius(1),
          child: Divider(),
        ),
      ),
      body: BlocBuilder<ExerciseLibraryBloc, ExerciseLibraryState>(
        builder: (context, state) {
          final selectedExercises = state.selectedExercises;
          final selectedMeditations = state.selectedMeditations;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Selected Exercise List",
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    fontFamily: "Poppins",
                    color: Color(0xfb646464),
                  ),
                ),
                const SizedBox(height: 12),

                if (selectedExercises.isEmpty && selectedMeditations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        "No exercises selected",
                        style: TextStyle(color: Colors.grey, fontFamily: "Poppins"),
                      ),
                    ),
                  ),

                ...selectedExercises.map((exercise) => ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            _buildThumbnail(exercise.imageUrl),
                            if (exercise.videoUrl != null)
                              const Icon(Icons.play_arrow_rounded, color: Colors.white),
                          ],
                        ),
                      ),
                      title: Text(
                        exercise.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xfb0A3547),
                        ),
                      ),
                      subtitle: Row(
                        children: [
                          SvgPicture.asset(
                            "assets/icons/exercise_time.svg",
                            width: 16,
                            height: 16,
                            colorFilter: const ColorFilter.mode(Colors.amber, BlendMode.srcIn),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            exercise.durationLabel,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, fontFamily: "Poppins"),
                          ),
                          if (exercise.repsLabel.isNotEmpty) ...[
                            const SizedBox(width: 12),
                            SvgPicture.asset(
                              "assets/icons/reps_count.svg",
                              width: 16,
                              height: 16,
                              colorFilter: const ColorFilter.mode(Colors.amber, BlendMode.srcIn),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              exercise.repsLabel,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, fontFamily: "Poppins"),
                            ),
                          ],
                        ],
                      ),
                      trailing: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => context.read<ExerciseLibraryBloc>().add(
                          ToggleExerciseSelectionEvent('exercise:${exercise.id}'),
                        ),
                        icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                      ),
                    )),

                ...selectedMeditations.map((m) => ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _buildThumbnail(m.imageUrl),
                      ),
                      title: Text(
                        m.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xfb0A3547),
                        ),
                      ),
                      subtitle: Text(
                        m.type ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontFamily: "Poppins", color: Color(0xfb3FA5B1)),
                      ),
                      trailing: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => context.read<ExerciseLibraryBloc>().add(
                          ToggleExerciseSelectionEvent('meditation:${m.id}'),
                        ),
                        icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                      ),
                    )),

                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 53,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Color(0xfb8D75754D), width: 1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Color(0xfb646464), size: 18),
                        SizedBox(width: 10),
                        Text(
                          "Add Exercises",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, fontFamily: "Poppins", color: Color(0xfb646464)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                CustomFormField(
                  label: "Routine Name",
                  hint: "e.g. Clinical Assessment – 14 Jul",
                  controller: _planNameCtrl,
                ),
                const SizedBox(height: 15),
                CustomFormField(
                  label: "Duration (Weeks)",
                  hint: "Enter number of weeks",
                  controller: _durationCtrl,
                ),
                const SizedBox(height: 15),
                const Text(
                  "Frequency",
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16, fontFamily: "Poppins", color: Color(0xfb646464)),
                ),
                const SizedBox(height: 5),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xfb8D75754D)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DropdownButton<String>(
                    value: _selectedFrequency,
                    isExpanded: true,
                    underline: const SizedBox(),
                    hint: const Text("Daily", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'Poppins', color: Color(0xfb939393))),
                    items: _frequencyData.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (value) => setState(() => _selectedFrequency = value),
                  ),
                ),
                const SizedBox(height: 15),
                CustomFormField(
                  label: "Contraindications",
                  hint: "Enter contraindications",
                  controller: _contraindicationsCtrl,
                ),
                const SizedBox(height: 15),
                CustomFormField(
                  label: "Doctor Notes (optional)",
                  hint: "Enter notes briefly",
                  maxLines: 2,
                  controller: _notesCtrl,
                ),
                const SizedBox(height: 15),
                _buildSessionsSection(),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 53,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xfb0A3547),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _isLoading ? null : () => _assign(context, state),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            "ASSIGN TO PATIENT",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: "Poppins", color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildThumbnail(String? imageUrl) {
    const size = 55.0;
    if (imageUrl != null && imageUrl.startsWith('http')) {
      return Image.network(imageUrl, width: size, height: size, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Image.asset(ExerciseLibrary.exerciseLibraryBg, width: size, height: size, fit: BoxFit.fill));
    }
    return Image.asset(ExerciseLibrary.exerciseLibraryBg, width: size, height: size, fit: BoxFit.fill);
  }
}
