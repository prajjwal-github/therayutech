import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/models/shared_document.dart';
import 'package:therayu_doctor/services/document_service.dart';
import 'package:therayu_doctor/services/file_pick.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shared-documents screen for the doctor.
///
/// Opened standalone (lists every document the doctor sent/received) or with a
/// recipient context (from a patient profile / appointment) so the doctor can
/// share a file with that patient and see this appointment's documents.
class DocumentsScreen extends StatefulWidget {
  final int? recipientId;
  final String recipientRole; // 'PATIENT' or 'DOCTOR'
  final int? appointmentId;
  final String title;

  const DocumentsScreen({
    super.key,
    this.recipientId,
    this.recipientRole = 'PATIENT',
    this.appointmentId,
    this.title = 'Documents',
  });

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final _service = DocumentService();
  late Future<List<SharedDocument>> _future;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<SharedDocument>> _load() {
    return widget.appointmentId != null
        ? _service.getDocumentsForAppointment(widget.appointmentId!)
        : _service.getDocuments();
  }

  void _refresh() => setState(() => _future = _load());

  Future<void> _pickAndShare() async {
    if (widget.recipientId == null) return;
    final picked = await pickSingleFile();
    if (picked == null) return;

    final note = await _askNote();
    if (!mounted) return;
    setState(() => _uploading = true);
    try {
      await _service.shareDocument(
        file: picked,
        recipientId: widget.recipientId!,
        recipientRole: widget.recipientRole,
        appointmentId: widget.appointmentId,
        note: note,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document shared')),
      );
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not share document: $e')),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _requestDocument() async {
    if (widget.recipientId == null) return;
    final controller = TextEditingController();
    final desc = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Request a document'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'What do you need?',
            hintText: 'e.g. Latest blood report, MRI scan',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Request'),
          ),
        ],
      ),
    );
    if (desc == null || desc.isEmpty || !mounted) return;
    try {
      await _service.requestDocument(
        recipientId: widget.recipientId!,
        appointmentId: widget.appointmentId,
        note: desc,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Requested from patient')),
      );
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send request: $e')),
      );
    }
  }

  Future<String?> _askNote() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('What is this document for?'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Description',
            hintText: 'e.g. X-ray report, lab result, prescription',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: const Text('Skip'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }

  Future<void> _open(SharedDocument d) async {
    try {
      final url = d.url ?? await _service.getDownloadUrl(d.id);
      final uri = Uri.parse(url);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not open');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open document: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (widget.recipientId != null)
            IconButton(
              icon: const Icon(Icons.assignment_add),
              tooltip: 'Request a document',
              onPressed: _requestDocument,
            ),
        ],
      ),
      floatingActionButton: widget.recipientId != null
          ? FloatingActionButton.extended(
              onPressed: _uploading ? null : _pickAndShare,
              icon: _uploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.upload_file),
              label: const Text('Share'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: FutureBuilder<List<SharedDocument>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: const [
                SizedBox(height: 120),
                Center(child: Text('Could not load documents.')),
              ]);
            }
            final docs = snap.data ?? [];
            if (docs.isEmpty) {
              return ListView(children: const [
                SizedBox(height: 120),
                Icon(Icons.folder_open, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Center(child: Text('No documents yet')),
              ]);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: docs.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final d = docs[i];
                final fromMe = d.ownerRole.toUpperCase() == 'DOCTOR';
                if (d.request) {
                  // A document you requested; waiting for the patient to upload.
                  return ListTile(
                    leading: const Icon(Icons.assignment_late_outlined,
                        color: Color(0xFFFFA000)),
                    title: Text(d.note?.isNotEmpty == true ? d.note! : 'Requested document',
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: const Text('Requested • awaiting upload'),
                  );
                }
                return ListTile(
                  leading: Icon(_iconFor(d.contentType), color: const Color(0xFF3FA5B1)),
                  title: Text(d.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    [
                      fromMe ? 'Shared by you' : 'Shared with you',
                      if (d.note != null && d.note!.isNotEmpty) d.note!,
                    ].join(' • '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => _open(d),
                );
              },
            );
          },
        ),
      ),
    );
  }

  IconData _iconFor(String? type) {
    final t = (type ?? '').toLowerCase();
    if (t.contains('pdf')) return Icons.picture_as_pdf;
    if (t.contains('image')) return Icons.image;
    if (t.contains('word') || t.contains('doc')) return Icons.description;
    if (t.contains('sheet') || t.contains('excel')) return Icons.table_chart;
    return Icons.insert_drive_file;
  }
}
