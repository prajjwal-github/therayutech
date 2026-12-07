import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/services/prescription_service.dart';

class PrescriptionFormScreen extends StatefulWidget {
  final int appointmentId;

  const PrescriptionFormScreen({super.key, required this.appointmentId});

  @override
  State<PrescriptionFormScreen> createState() => _PrescriptionFormScreenState();
}

class _PrescriptionFormScreenState extends State<PrescriptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _medicineCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController();
  final _allergiesCtrl = TextEditingController();

  String? _selectedFrequency;
  int? _durationDays;
  final _durationCtrl = TextEditingController();
  bool _isLoading = false;

  /// Medicines queued for this prescription. The doctor can add several before
  /// saving them all in one go (multiple prescriptions per visit).
  final List<Map<String, dynamic>> _pending = [];

  final _frequencyOptions = ['Once daily', 'Twice daily', 'Thrice daily', 'Once weekly', 'As needed'];

  final _service = PrescriptionService();

  // ── Dose templates (reusable prescriptions, persisted on-device) ───────────
  static const _storage = FlutterSecureStorage();
  static const _templatesKey = 'dose_templates';
  List<Map<String, dynamic>> _templates = [];

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    try {
      final raw = await _storage.read(key: _templatesKey);
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        setState(() =>
            _templates = list.cast<Map<String, dynamic>>());
      }
    } catch (_) {/* ignore corrupt store */}
  }

  Future<void> _persistTemplates() async {
    await _storage.write(key: _templatesKey, value: jsonEncode(_templates));
  }

  Future<void> _saveCurrentAsTemplate() async {
    final m = _currentAsMap();
    if (m == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a medicine name to save a template')),
      );
      return;
    }
    // Avoid duplicates by medicine name.
    _templates.removeWhere((t) =>
        (t['medicineName'] as String?)?.toLowerCase() ==
        (m['medicineName'] as String).toLowerCase());
    _templates.insert(0, m);
    if (_templates.length > 20) _templates = _templates.sublist(0, 20);
    await _persistTemplates();
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${m['medicineName']}" as a template')),
      );
    }
  }

  void _applyTemplate(Map<String, dynamic> t) {
    _medicineCtrl.text = (t['medicineName'] ?? '').toString();
    _dosageCtrl.text = (t['dosage'] ?? '').toString();
    _instructionsCtrl.text = (t['instructions'] ?? '').toString();
    _durationDays = t['durationDays'] as int?;
    _durationCtrl.text = _durationDays?.toString() ?? '';
    setState(() => _selectedFrequency = t['frequency'] as String?);
  }

  Future<void> _pickTemplate() async {
    if (_templates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No saved templates yet')),
      );
      return;
    }
    final chosen = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(12),
        children: [
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Dose Templates',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15)),
          ),
          ..._templates.map((t) => ListTile(
                title: Text((t['medicineName'] ?? '').toString(),
                    style: const TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                subtitle: Text([
                  if ((t['dosage'] ?? '').toString().isNotEmpty) t['dosage'],
                  if (t['frequency'] != null) t['frequency'],
                  if (t['durationDays'] != null) '${t['durationDays']} days',
                ].join(' · '),
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.red, size: 20),
                  onPressed: () async {
                    _templates.remove(t);
                    await _persistTemplates();
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) setState(() {});
                  },
                ),
                onTap: () => Navigator.pop(ctx, t),
              )),
        ],
      ),
    );
    if (chosen != null) _applyTemplate(chosen);
  }

  // ── Allergy safety check ───────────────────────────────────────────────────
  List<String> get _allergyTokens => _allergiesCtrl.text
      .toLowerCase()
      .split(RegExp(r'[,\n]'))
      .map((s) => s.trim())
      .where((s) => s.length >= 3)
      .toList();

  /// Returns the matching allergy token if the medicine name clashes, else null.
  String? _allergyConflict(String medicineName) {
    final name = medicineName.toLowerCase();
    for (final a in _allergyTokens) {
      if (name.contains(a)) return a;
    }
    return null;
  }

  /// Shows a blocking confirm if the medicine clashes with a recorded allergy.
  /// Returns true if it's safe to proceed.
  Future<bool> _passesAllergyCheck(String medicineName) async {
    final hit = _allergyConflict(medicineName);
    if (hit == null) return true;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFC62828)),
            SizedBox(width: 8),
            Text('Allergy warning',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 16)),
          ],
        ),
        content: Text(
          '"$medicineName" matches a recorded allergy ("$hit"). '
          'Are you sure you want to prescribe it?',
          style: const TextStyle(fontFamily: 'Poppins'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC62828)),
            child: const Text('Prescribe anyway'),
          ),
        ],
      ),
    );
    return proceed == true;
  }

  /// Snapshot the current form fields as a medicine map, or null if the
  /// required medicine name is empty.
  Map<String, dynamic>? _currentAsMap() {
    final name = _medicineCtrl.text.trim();
    if (name.isEmpty) return null;
    return {
      'medicineName': name,
      'dosage': _dosageCtrl.text.trim(),
      'frequency': _selectedFrequency,
      'durationDays': _durationDays,
      'instructions': _instructionsCtrl.text.trim(),
    };
  }

  void _clearForm() {
    _medicineCtrl.clear();
    _dosageCtrl.clear();
    _instructionsCtrl.clear();
    _durationCtrl.clear();
    setState(() {
      _selectedFrequency = null;
      _durationDays = null;
    });
  }

  Future<void> _addAnother() async {
    final m = _currentAsMap();
    if (m == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a medicine name first')),
      );
      return;
    }
    if (!await _passesAllergyCheck(m['medicineName'] as String)) return;
    setState(() => _pending.add(m));
    _clearForm();
  }

  @override
  void dispose() {
    _medicineCtrl.dispose();
    _dosageCtrl.dispose();
    _instructionsCtrl.dispose();
    _durationCtrl.dispose();
    _allergiesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Collect any queued medicines plus whatever is currently in the form.
    final all = <Map<String, dynamic>>[..._pending];
    final current = _currentAsMap();
    if (current != null) all.add(current);
    if (all.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one medicine')),
      );
      return;
    }
    // Allergy guard across every medicine about to be saved.
    for (final m in all) {
      if (!await _passesAllergyCheck(m['medicineName'] as String)) return;
    }
    setState(() => _isLoading = true);
    try {
      for (final m in all) {
        await _service.addPrescription(
          appointmentId: widget.appointmentId,
          medicineName: m['medicineName'] as String,
          dosage: m['dosage'] as String? ?? '',
          frequency: m['frequency'] as String?,
          durationDays: m['durationDays'] as int?,
          instructions: m['instructions'] as String? ?? '',
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Prescription saved successfully')),
        );
        // Guided flow tail: offer to close out the visit.
        final complete = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Mark appointment complete?',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 16)),
            content: const Text(
                'The prescription is saved. Do you want to mark this appointment as completed?',
                style: TextStyle(fontFamily: 'Poppins')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not now')),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF35A5B1)),
                child: const Text('Mark Complete'),
              ),
            ],
          ),
        );
        if (complete == true) {
          try {
            await DoctorServices()
                .updateAppointmentStatus(widget.appointmentId, 'COMPLETED');
          } catch (_) {
            // Non-fatal — the doctor can still mark it from the list.
          }
        }
        if (mounted) Navigator.of(context, rootNavigator: true).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't save prescription. Please try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Prescribe Medicine',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0A3547),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F7FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Known allergies (optional)'),
              TextFormField(
                controller: _allergiesCtrl,
                decoration: _inputDecoration(
                    'e.g. Penicillin, Ibuprofen — comma separated'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 6),
              const Text(
                "You'll be warned before prescribing anything that matches.",
                style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 11, color: Color(0xFF8A8A8A)),
              ),
              const SizedBox(height: 16),
              // Template shortcuts
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _pickTemplate,
                      icon: const Icon(Icons.bookmarks_outlined,
                          size: 18, color: Color(0xFF35A5B1)),
                      label: Text('Templates (${_templates.length})',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12.5,
                              color: Color(0xFF35A5B1))),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF35A5B1)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _saveCurrentAsTemplate,
                      icon: const Icon(Icons.save_outlined,
                          size: 18, color: Color(0xFF35A5B1)),
                      label: const Text('Save as template',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12.5,
                              color: Color(0xFF35A5B1))),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF35A5B1)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _label('Medicine Name *'),
              TextFormField(
                controller: _medicineCtrl,
                decoration: _inputDecoration('e.g. Ibuprofen 400mg'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              _label('Dosage'),
              TextFormField(
                controller: _dosageCtrl,
                decoration: _inputDecoration('e.g. 1 tablet'),
              ),
              const SizedBox(height: 16),
              _label('Frequency'),
              DropdownButtonFormField<String>(
                initialValue: _selectedFrequency,
                decoration: _inputDecoration('Select frequency'),
                items: _frequencyOptions
                    .map((f) => DropdownMenuItem(value: f, child: Text(f, style: const TextStyle(fontFamily: 'Poppins'))))
                    .toList(),
                onChanged: (v) => setState(() => _selectedFrequency = v),
              ),
              const SizedBox(height: 16),
              _label('Duration (days)'),
              TextFormField(
                controller: _durationCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('e.g. 7'),
                onChanged: (v) => _durationDays = int.tryParse(v),
              ),
              const SizedBox(height: 16),
              _label('Instructions'),
              TextFormField(
                controller: _instructionsCtrl,
                maxLines: 3,
                decoration: _inputDecoration('e.g. Take after meals'),
              ),
              const SizedBox(height: 16),
              // Add the current medicine to the list and start a fresh entry.
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _addAnother,
                icon: const Icon(Icons.add, color: Color(0xFF35A5B1)),
                label: const Text('Add another medicine',
                    style: TextStyle(
                        fontFamily: 'Poppins', color: Color(0xFF35A5B1))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF35A5B1)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              if (_pending.isNotEmpty) ...[
                const SizedBox(height: 16),
                _label('Added medicines (${_pending.length})'),
                ..._pending.asMap().entries.map((e) => Card(
                      elevation: 0,
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        dense: true,
                        title: Text('${e.value['medicineName']}',
                            style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                        subtitle: Text([
                          if ((e.value['dosage'] ?? '').toString().isNotEmpty)
                            e.value['dosage'],
                          if (e.value['frequency'] != null)
                            e.value['frequency'],
                          if (e.value['durationDays'] != null)
                            '${e.value['durationDays']} days',
                        ].join(' · '),
                            style: const TextStyle(
                                fontFamily: 'Poppins', fontSize: 12)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red, size: 20),
                          onPressed: () =>
                              setState(() => _pending.removeAt(e.key)),
                        ),
                      ),
                    )),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF35A5B1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Prescription', style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF0A3547))),
      );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF35A5B1))),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );
}
