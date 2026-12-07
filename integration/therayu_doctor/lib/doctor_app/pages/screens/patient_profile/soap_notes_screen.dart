import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/services/user_api_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Doctor view: write & review SOAP progress notes for a patient.
class SoapNotesScreen extends StatefulWidget {
  final int userId;
  const SoapNotesScreen({super.key, required this.userId});

  @override
  State<SoapNotesScreen> createState() => _SoapNotesScreenState();
}

class _SoapNotesScreenState extends State<SoapNotesScreen> {
  final _service = UserApiService();
  late Future<List<Map<String, dynamic>>> _future;

  // #16 (light): reusable SOAP templates, persisted on-device.
  static const _storage = FlutterSecureStorage();
  static const _templatesKey = 'soap_templates';
  List<Map<String, dynamic>> _templates = [];

  @override
  void initState() {
    super.initState();
    _future = _service.fetchSoapNotes(widget.userId);
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    try {
      final raw = await _storage.read(key: _templatesKey);
      if (raw != null && raw.isNotEmpty) {
        _templates = (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
      }
    } catch (_) {/* ignore */}
  }

  Future<void> _saveTemplate(Map<String, dynamic> t) async {
    final name = t['name']?.toString() ?? 'Template';
    _templates.removeWhere((x) => x['name'] == name);
    _templates.insert(0, t);
    if (_templates.length > 15) _templates = _templates.sublist(0, 15);
    await _storage.write(key: _templatesKey, value: jsonEncode(_templates));
  }

  void _reload() =>
      setState(() => _future = _service.fetchSoapNotes(widget.userId));

  Future<void> _addDialog() async {
    final s = TextEditingController();
    final o = TextEditingController();
    final a = TextEditingController();
    final p = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('New SOAP note',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_templates.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      icon: const Icon(Icons.bookmarks_outlined,
                          size: 18, color: Color(secondaryColor)),
                      label: Text('Use template (${_templates.length})',
                          style: const TextStyle(
                              color: Color(secondaryColor), fontSize: 12.5)),
                      onPressed: () async {
                        final t = await _pickTemplate(ctx);
                        if (t != null) {
                          s.text = (t['subjective'] ?? '').toString();
                          o.text = (t['objective'] ?? '').toString();
                          a.text = (t['assessment'] ?? '').toString();
                          p.text = (t['plan'] ?? '').toString();
                          setLocal(() {});
                        }
                      },
                    ),
                  ),
                _field(s, 'Subjective', 'Patient-reported symptoms'),
                _field(o, 'Objective', 'Exam findings, measurements'),
                _field(a, 'Assessment', 'Clinical impression / progress'),
                _field(p, 'Plan', 'Next steps, exercises, review'),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                final name = await _promptTemplateName(ctx);
                if (name == null || name.trim().isEmpty) return;
                await _saveTemplate({
                  'name': name.trim(),
                  'subjective': s.text.trim(),
                  'objective': o.text.trim(),
                  'assessment': a.text.trim(),
                  'plan': p.text.trim(),
                });
                setLocal(() {});
              },
              child: const Text('Save as template'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(secondaryColor)),
              onPressed: () async {
                if (s.text.trim().isEmpty &&
                    o.text.trim().isEmpty &&
                    a.text.trim().isEmpty &&
                    p.text.trim().isEmpty) {
                  return;
                }
                final ok = await _service.addSoapNote(widget.userId, {
                  'subjective': s.text.trim(),
                  'objective': o.text.trim(),
                  'assessment': a.text.trim(),
                  'plan': p.text.trim(),
                });
                if (ctx.mounted) Navigator.pop(ctx, ok);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) _reload();
  }

  Future<Map<String, dynamic>?> _pickTemplate(BuildContext ctx) {
    return showModalBottomSheet<Map<String, dynamic>>(
      context: ctx,
      backgroundColor: Colors.white,
      builder: (c) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(12),
        children: [
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('SOAP Templates',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15)),
          ),
          ..._templates.map((t) => ListTile(
                title: Text((t['name'] ?? '').toString(),
                    style: const TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.red, size: 20),
                  onPressed: () async {
                    _templates.remove(t);
                    await _storage.write(
                        key: _templatesKey, value: jsonEncode(_templates));
                    if (c.mounted) Navigator.pop(c);
                    setState(() {});
                  },
                ),
                onTap: () => Navigator.pop(c, t),
              )),
        ],
      ),
    );
  }

  Future<String?> _promptTemplateName(BuildContext ctx) {
    final c = TextEditingController();
    return showDialog<String>(
      context: ctx,
      builder: (d) => AlertDialog(
        title: const Text('Template name',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 15)),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(
              hintText: 'e.g. Low-back follow-up', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(secondaryColor)),
            onPressed: () => Navigator.pop(d, c.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String hint) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextField(
          controller: c,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12),
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0A3547),
        title: const Text('SOAP Notes',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(secondaryColor),
        onPressed: _addDialog,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New note', style: TextStyle(color: Colors.white)),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final notes = snap.data ?? [];
          if (notes.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No progress notes yet.\nTap "New note" to record a SOAP note.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontFamily: 'Poppins', color: Color(0xFF5A5A5A)),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notes.length,
            itemBuilder: (context, i) => _noteCard(notes[i]),
          );
        },
      ),
    );
  }

  Widget _noteCard(Map<String, dynamic> n) {
    final at = (n['createdAt'] ?? '').toString();
    final date = at.length >= 10 ? at.substring(0, 10) : at;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(date,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: Color(secondaryColor))),
          const SizedBox(height: 8),
          _line('S', n['subjective']),
          _line('O', n['objective']),
          _line('A', n['assessment']),
          _line('P', n['plan']),
        ],
      ),
    );
  }

  Widget _line(String tag, dynamic value) {
    final v = (value ?? '').toString().trim();
    if (v.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Color(0xFFEAF6F7), shape: BoxShape.circle),
            child: Text(tag,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    color: Color(secondaryColor))),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(v,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFF3A3A3A))),
          ),
        ],
      ),
    );
  }
}
