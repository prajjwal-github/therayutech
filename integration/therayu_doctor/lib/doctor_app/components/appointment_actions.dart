import 'package:flutter/material.dart';
import 'package:therayu_doctor/services/assessment_service.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/progressive_assessment_service.dart';

/// Route + sub-type for a stored assessment name.
class _AssessmentTarget {
  final String route;
  final String? subType;
  const _AssessmentTarget(this.route, this.subType);
}

/// Yes/"Not now" prompt used by the post-completion guided flow.
Future<bool?> _flowPrompt(
  BuildContext host,
  String title,
  String body,
  String confirmLabel,
) {
  return showDialog<bool>(
    context: host,
    builder: (ctx) => AlertDialog(
      title: Text(title,
          style: const TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 16)),
      content: Text(body, style: const TextStyle(fontFamily: 'Poppins')),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF35A5B1)),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}

/// Guided follow-up: assign exercises → write prescription → finish. Each step
/// is optional ("Not now").
///
/// This flow previously only ran when an assessment was opened from the live
/// consultation notes sheet, so it never appeared on the normal
/// appointment → assessment / Mark Complete paths. Call it after an assessment
/// is saved and after a successful COMPLETED status update.
///
/// [host] must be a long-lived context (the screen's), not a bottom-sheet's.
Future<void> runPostCompletionFlow(
  BuildContext host, {
  required int appointmentId,
  String exerciseBody =
      'Appointment completed. Assign exercises for this consultation?',
  // The assessment screens already show their own "Assessment Saved" dialog,
  // so that path suppresses this to avoid two confirmations in a row.
  bool showDoneDialog = true,
  String doneTitle = 'Appointment Completed',
  String doneBody = 'This consultation has been marked complete.',
}) async {
  final navigator = Navigator.of(host, rootNavigator: true);

  final assignEx = await _flowPrompt(
      host, 'Assign exercises?', exerciseBody, 'Assign Exercises');
  if (assignEx == true && host.mounted) {
    await navigator
        .pushNamed('assign_exercise', arguments: {'appointmentId': appointmentId});
  }
  if (!host.mounted) return;

  final writeRx = await _flowPrompt(host, 'Write a prescription?',
      'Add a prescription for this consultation?', 'Write Prescription');
  if (writeRx == true && host.mounted) {
    await navigator.pushNamed('prescription_form',
        arguments: {'appointmentId': appointmentId});
  }
  if (!host.mounted || !showDoneDialog) return;

  await showDialog<void>(
    context: host,
    builder: (ctx) => AlertDialog(
      title: Text(doneTitle,
          style: const TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 16)),
      content: Text(doneBody, style: const TextStyle(fontFamily: 'Poppins')),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF35A5B1)),
          child: const Text('Finish'),
        ),
      ],
    ),
  );
}

/// Map a saved assessment name ("Clinical Assessment", …) back to the screen
/// that edits it, so a saved assessment reopens directly.
_AssessmentTarget? _targetFor(String? assessmentType) {
  final t = (assessmentType ?? '').toLowerCase();
  if (t.isEmpty) return null;
  if (t.contains('ayurved')) return const _AssessmentTarget('ayurvedic_assessment', null);
  if (t.contains('neuro')) {
    return const _AssessmentTarget('physiotherapy_assessment', 'Neurological');
  }
  if (t.contains('community')) {
    return const _AssessmentTarget('physiotherapy_assessment', 'Community');
  }
  if (t.contains('clinical')) {
    return const _AssessmentTarget('physiotherapy_assessment', 'Clinical');
  }
  return null;
}

/// Open the assessment for an appointment.
///
/// If one was already saved, it reopens **that** assessment directly with its
/// saved data prefilled — no type selection. Only a brand-new assessment shows
/// the type picker. Editing stays available even after the visit is completed.
///
/// [host] must be a long-lived context (the screen's), not a bottom-sheet's.
Future<void> showAssessmentTypePicker(
  BuildContext host, {
  required int appointmentId,
  required int patientId,
}) async {
  // Already assessed? Reopen it directly, prefilled.
  try {
    final existing = await AssessmentService().getAssessment(appointmentId);
    final target = _targetFor(existing?['assessmentType'] as String?);
    if (target != null) {
      if (!host.mounted) return;
      await Navigator.of(host, rootNavigator: true).pushNamed(
        target.route,
        arguments: {
          'appointmentId': appointmentId,
          'patientId': patientId,
          if (target.subType != null) 'subType': target.subType,
        },
      );
      // Assessment closed — offer the follow-ups (exercises, prescription).
      if (!host.mounted) return;
      await runPostCompletionFlow(
        host,
        appointmentId: appointmentId,
        exerciseBody: 'Assessment saved. Assign exercises for this consultation?',
        showDoneDialog: false,
      );
      return;
    }
  } catch (_) {
    // Couldn't check (offline / none saved) — fall through to the picker.
  }

  // No assessment yet — let the doctor pick the type once.
  final spec = (await AuthService.getDoctorSpecialisation() ?? '');
  final qual = (await AuthService.getDoctorQualification() ?? '');
  final p = '$spec $qual'.toLowerCase();
  final unknown = p.trim().isEmpty;
  final showNeuro = unknown || p.contains('neuro');
  final showCommunity = unknown || p.contains('community') || p.contains('women');
  final showAyurvedic = unknown || p.contains('bams') || p.contains('ayurved');
  final showClinical = unknown ||
      p.contains('bpt') ||
      p.contains('ortho') ||
      p.contains('manual') ||
      p.contains('sport') ||
      !(showNeuro || showCommunity || showAyurvedic);
  // On a follow-up visit (2nd+ appointment with this doctor) the doctor should
  // usually record a Progressive Assessment, so offer it as the default first
  // option — while still allowing a full re-assessment of any type below.
  bool isFollowUp = false;
  try {
    isFollowUp = await ProgressiveAssessmentService().isEligible(appointmentId);
  } catch (_) {}
  if (!host.mounted) return;

  Widget tile(BuildContext sheetCtx, IconData icon, String label, String route,
      String? subType) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: const Color(0xFF3FA5B1)),
      title: Text(label, style: const TextStyle(fontFamily: 'Poppins')),
      onTap: () async {
        Navigator.pop(sheetCtx); // close the picker sheet
        await Navigator.of(host, rootNavigator: true).pushNamed(route, arguments: {
          'appointmentId': appointmentId,
          'patientId': patientId,
          if (subType != null) 'subType': subType,
        });
        // Assessment closed — offer the follow-ups (exercises, prescription).
        if (!host.mounted) return;
        await runPostCompletionFlow(
          host,
          appointmentId: appointmentId,
          exerciseBody: 'Assessment saved. Assign exercises for this consultation?',
          showDoneDialog: false,
        );
      },
    );
  }

  showModalBottomSheet(
    context: host,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Assessment Type',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF0A3547))),
          const SizedBox(height: 20),
          if (isFollowUp) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.trending_up, color: Color(0xFF3FA5B1)),
              title: const Text('Progressive Assessment (follow-up)',
                  style: TextStyle(
                      fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
              subtitle: const Text('Recommended for a return visit',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12)),
              onTap: () async {
                Navigator.pop(sheetCtx);
                await Navigator.of(host, rootNavigator: true).pushNamed(
                  'progressive_assessment',
                  arguments: {'appointmentId': appointmentId},
                );
                if (!host.mounted) return;
                await runPostCompletionFlow(
                  host,
                  appointmentId: appointmentId,
                  exerciseBody:
                      'Assessment saved. Assign exercises for this consultation?',
                  showDoneDialog: false,
                );
              },
            ),
            const Divider(),
          ],
          if (showClinical)
            tile(sheetCtx, Icons.medical_services_outlined,
                'Clinical Assessment', 'physiotherapy_assessment', 'Clinical'),
          if (showNeuro)
            tile(sheetCtx, Icons.psychology_outlined,
                'Neurological Assessment', 'physiotherapy_assessment',
                'Neurological'),
          if (showCommunity)
            tile(sheetCtx, Icons.groups_outlined, 'Community Assessment',
                'physiotherapy_assessment', 'Community'),
          if (showAyurvedic)
            tile(sheetCtx, Icons.self_improvement_outlined,
                'Ayurvedic Assessment', 'ayurvedic_assessment', null),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
