import 'package:flutter/material.dart';
import 'package:therayu_doctor/services/assessment_service.dart';
import 'package:therayu_doctor/services/report/report_pdf_service.dart';

class ConsultationNotesSheet extends StatefulWidget {
  final VoidCallback onClose;
  final int appointmentId;
  final String? patientName;

  const ConsultationNotesSheet({
    super.key,
    required this.onClose,
    required this.appointmentId,
    this.patientName,
  });

  @override
  State<ConsultationNotesSheet> createState() => _ConsultationNotesSheetState();
}

class _ConsultationNotesSheetState extends State<ConsultationNotesSheet> {
  bool _hasAssessment = false;
  bool _checkingAssessment = true;
  bool _deletingAssessment = false;
  bool _generatingReport = false;

  @override
  void initState() {
    super.initState();
    _checkExistingAssessment();
  }

  Future<void> _checkExistingAssessment() async {
    try {
      final data = await AssessmentService().getAssessment(widget.appointmentId);
      if (mounted) setState(() { _hasAssessment = data != null; _checkingAssessment = false; });
    } catch (_) {
      if (mounted) setState(() => _checkingAssessment = false);
    }
  }

  Future<void> _deleteAssessment() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Assessment',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        content: const Text('Are you sure you want to delete this assessment?',
            style: TextStyle(fontFamily: 'Poppins')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _deletingAssessment = true);
    try {
      await AssessmentService().deleteAssessment(widget.appointmentId);
      if (mounted) setState(() { _hasAssessment = false; _deletingAssessment = false; });
    } catch (e) {
      if (mounted) {
        setState(() => _deletingAssessment = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't delete the note. Please try again.")));
      }
    }
  }

  Future<void> _downloadAssessmentReport() async {
    setState(() => _generatingReport = true);
    try {
      final ok = await ReportPdfService().shareAssessmentReport(
        widget.appointmentId,
        patientName: widget.patientName,
      );
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No assessment found to export.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't generate the report. Please try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _generatingReport = false);
    }
  }

  Future<bool?> _flowPrompt(String title, String body, String confirmLabel) {
    return showDialog<bool>(
      context: context,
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

  void _showAssessmentPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Assessment Type',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0A3547),
              ),
            ),
            const SizedBox(height: 16),
            _assessmentOption(context, label: 'Ayurvedic Assessment',
                route: 'ayurvedic_assessment'),
            const SizedBox(height: 12),
            _assessmentOption(context, label: 'Clinical Assessment',
                route: 'physiotherapy_assessment', subType: 'Clinical'),
            const SizedBox(height: 12),
            _assessmentOption(context, label: 'Neurological Assessment',
                route: 'physiotherapy_assessment', subType: 'Neurological'),
            const SizedBox(height: 12),
            _assessmentOption(context, label: 'Community Assessment',
                route: 'physiotherapy_assessment', subType: 'Community'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _assessmentOption(BuildContext context,
      {required String label, required String route, String? subType}) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () async {
          final navigator = Navigator.of(context, rootNavigator: true);
          Navigator.pop(context);
          await navigator.pushNamed(
            route,
            arguments: {
              'appointmentId': widget.appointmentId,
              if (subType != null) 'subType': subType,
            },
          );
          if (!mounted) return;
          _checkExistingAssessment();
          // Guided flow (CR #5): assess → exercise → prescription. Each step
          // optional (partial saving).
          final assignEx = await _flowPrompt('Assign exercises?',
              'Assessment updated. Assign exercises for this consultation?',
              'Assign Exercises');
          if (assignEx == true && mounted) {
            await navigator.pushNamed('assign_exercise',
                arguments: {'appointmentId': widget.appointmentId});
          }
          if (!mounted) return;
          final writeRx = await _flowPrompt('Write a prescription?',
              'Add a prescription for this consultation?', 'Write Prescription');
          if (writeRx == true && mounted) {
            navigator.pushNamed('prescription_form',
                arguments: {'appointmentId': widget.appointmentId});
          }
        },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF35A5B1)),
          foregroundColor: const Color(0xFF35A5B1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(label,
            style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w500)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(blurRadius: 12, color: Colors.black26)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            " Consultation Notes",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xfb263238),
              fontFamily: "Poppins",
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Type your consultation notes here.....',
              hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              isDense: true,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 14),

          // Assessment status banner
          if (_checkingAssessment)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: LinearProgressIndicator(color: Color(0xFF35A5B1)),
            )
          else if (_hasAssessment)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF35A5B1).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF35A5B1).withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.assignment_turned_in_outlined,
                      size: 16, color: Color(0xFF35A5B1)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Assessment saved',
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: Color(0xFF35A5B1),
                            fontWeight: FontWeight.w500)),
                  ),
                  if (_generatingReport)
                    const SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF35A5B1)))
                  else
                    GestureDetector(
                      onTap: _downloadAssessmentReport,
                      child: const Icon(Icons.picture_as_pdf_outlined,
                          size: 18, color: Color(0xFF35A5B1)),
                    ),
                  const SizedBox(width: 14),
                  if (_deletingAssessment)
                    const SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red))
                  else
                    GestureDetector(
                      onTap: _deleteAssessment,
                      child: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    ),
                ],
              ),
            ),

          // Compact action row — three equal quick-actions instead of three
          // tall stacked buttons, so they read as intentional, not cramped.
          Row(
            children: [
              _quickAction(
                icon: Icons.assignment_outlined,
                label: _hasAssessment ? 'Re-assess' : 'Assess',
                filled: true,
                onTap: () => _showAssessmentPicker(context),
              ),
              const SizedBox(width: 10),
              _quickAction(
                icon: Icons.fitness_center,
                label: 'Exercise',
                onTap: () => Navigator.of(context, rootNavigator: true).pushNamed(
                  'assign_exercise',
                  arguments: {'appointmentId': widget.appointmentId},
                ),
              ),
              const SizedBox(width: 10),
              _quickAction(
                icon: Icons.medication_outlined,
                label: 'Medicine',
                onTap: () => Navigator.of(context, rootNavigator: true).pushNamed(
                  'prescription_form',
                  arguments: {'appointmentId': widget.appointmentId},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    const teal = Color(0xfb3FA5B1);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: filled ? teal : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: teal),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: filled ? Colors.white : teal),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: filled ? Colors.white : teal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
