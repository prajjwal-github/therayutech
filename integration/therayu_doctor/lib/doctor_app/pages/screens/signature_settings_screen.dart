import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:therayu_doctor/services/report/report_pdf_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Lets the doctor save a signature image that is stamped on every generated
/// report/prescription PDF (see ReportPdfService.signatureKey).
class SignatureSettingsScreen extends StatefulWidget {
  const SignatureSettingsScreen({super.key});

  @override
  State<SignatureSettingsScreen> createState() =>
      _SignatureSettingsScreenState();
}

class _SignatureSettingsScreenState extends State<SignatureSettingsScreen> {
  static const _storage = FlutterSecureStorage();
  String? _dataUri;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await _storage.read(key: ReportPdfService.signatureKey);
    setState(() {
      _dataUri = (v != null && v.isNotEmpty) ? v : null;
      _loading = false;
    });
  }

  Future<void> _pick() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (picked == null) return;
    final bytes = await File(picked.path).readAsBytes();
    final ext = picked.path.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
    final uri = 'data:image/$ext;base64,${base64Encode(bytes)}';
    await _storage.write(key: ReportPdfService.signatureKey, value: uri);
    setState(() => _dataUri = uri);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            backgroundColor: Color(secondaryColor),
            content: Text('Signature saved — it will appear on your reports')),
      );
    }
  }

  Future<void> _remove() async {
    await _storage.delete(key: ReportPdfService.signatureKey);
    setState(() => _dataUri = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0A3547),
        title: const Text('Signature & Stamp',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Add a signature image (ideally on a transparent or white '
                  'background). It will be stamped at the bottom of every '
                  'prescription and report PDF you generate.',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      height: 1.5,
                      color: Color(0xFF5A5A5A)),
                ),
                const SizedBox(height: 20),
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  alignment: Alignment.center,
                  child: _dataUri == null
                      ? const Text('No signature saved',
                          style: TextStyle(
                              fontFamily: 'Poppins', color: Color(0xFF8A8A8A)))
                      : Padding(
                          padding: const EdgeInsets.all(16),
                          child: Image.memory(
                            base64Decode(_dataUri!.split(',').last),
                            fit: BoxFit.contain,
                          ),
                        ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _pick,
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(secondaryColor),
                        padding: const EdgeInsets.symmetric(vertical: 14)),
                    icon: const Icon(Icons.upload_outlined),
                    label: Text(_dataUri == null
                        ? 'Upload signature'
                        : 'Replace signature'),
                  ),
                ),
                if (_dataUri != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _remove,
                      style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFC62828),
                          side: const BorderSide(color: Color(0xFFC62828)),
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Remove signature'),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
