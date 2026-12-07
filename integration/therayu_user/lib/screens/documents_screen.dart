import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/shared_document.dart';
import 'package:therayu_user/services/appointment_service.dart';
import 'package:therayu_user/services/document_service.dart';
import 'package:therayu_user/services/file_pick.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

/// Patient's documents: files shared with a doctor and files doctors shared
/// with the patient. With a [doctorId] context (from an appointment) the patient
/// can also upload + share a file with that doctor.
class DocumentsScreen extends StatefulWidget {
  final int? doctorId;
  final int? appointmentId;
  final String title;

  const DocumentsScreen({
    super.key,
    this.doctorId,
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

  /// Let the patient choose one of their booked doctors (any past or upcoming
  /// appointment) to share with, returning the chosen appointmentId. The backend
  /// resolves the doctor from the appointment.
  Future<int?> _pickBookedDoctor() async {
    List<Map<String, dynamic>> schedule;
    try {
      schedule = await AppointmentService().getSchedule();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).docLoadAppointmentsError)),
        );
      }
      return null;
    }
    // Keep the latest appointment per doctor so the list isn't cluttered.
    final byDoctor = <String, Map<String, dynamic>>{};
    for (final a in schedule) {
      final apptId = a['appointmentId'];
      if (apptId == null) continue;
      final name = (a['name'] ?? a['title'] ?? 'Doctor').toString();
      byDoctor.putIfAbsent(name, () => a);
    }
    if (!mounted) return null;
    if (byDoctor.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).docBookFirst)),
      );
      return null;
    }
    final doctors = byDoctor.entries.toList();
    return showModalBottomSheet<int>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(AppLocalizations.of(context).docShareWith,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            const Divider(height: 1),
            ...doctors.map((e) {
              final a = e.value;
              return ListTile(
                leading: const Icon(Icons.person_outline, color: Color(secondaryColor)),
                title: Text(e.key),
                subtitle: a['appointmentDate'] != null
                    ? Text(a['appointmentDate'].toString())
                    : null,
                onTap: () => Navigator.pop(ctx, a['appointmentId'] as int),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndShare() async {
    int? doctorId = widget.doctorId;
    int? appointmentId = widget.appointmentId;
    // No appointment/doctor context (opened from Home/Profile) — let the patient
    // choose which booked doctor to share with (any past or upcoming booking).
    if (doctorId == null && appointmentId == null) {
      appointmentId = await _pickBookedDoctor();
      if (appointmentId == null) return;
    }
    final picked = await pickSingleFile();
    if (picked == null) return;
    final note = await _askNote();
    if (!mounted) return;
    setState(() => _uploading = true);
    try {
      await _service.shareWithDoctor(
        file: picked,
        doctorId: doctorId,
        appointmentId: appointmentId,
        note: note,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).docShared)));
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).docShareError)));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  /// Upload a file to satisfy a doctor's document request. Shares it with the
  /// requesting doctor (the request row's owner) on the same appointment.
  Future<void> _fulfillRequest(SharedDocument requestDoc) async {
    final picked = await pickSingleFile();
    if (picked == null || !mounted) return;
    setState(() => _uploading = true);
    try {
      await _service.shareWithDoctor(
        file: picked,
        doctorId: requestDoc.ownerId,
        appointmentId: requestDoc.appointmentId,
        note: requestDoc.note, // keep the doctor's description on the reply
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).docUploaded)));
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).docUploadError)));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<String?> _askNote() async {
    final t = AppLocalizations.of(context);
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.docWhatFor),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: t.invDescription,
            hintText: t.docNoteHint,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, ''), child: Text(t.onboardSkip)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(t.docShare),
          ),
        ],
      ),
    );
  }

  Future<void> _open(SharedDocument d) async {
    try {
      final url = d.url ?? await _service.getDownloadUrl(d.id);
      if (!await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
        throw Exception('Could not open');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).docOpenError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.title == 'Documents' ? t.rowDocuments : widget.title)),
      // Always available: with an appointment/doctor it shares with that doctor;
      // otherwise the patient picks one of their booked doctors. (Was gated on
      // doctorId only, so the button was hidden even from an appointment, which
      // passes appointmentId — that's why sharing seemed impossible.)
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(secondaryColor),
        onPressed: _uploading ? null : _pickAndShare,
        icon: _uploading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.upload_file, color: Colors.white),
        label: Text(t.docShare, style: const TextStyle(color: Colors.white)),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: FutureBuilder<List<SharedDocument>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: [
                const SizedBox(height: 120),
                Center(child: Text(t.docsLoadError)),
              ]);
            }
            final docs = snap.data ?? [];
            if (docs.isEmpty) {
              return ListView(children: [
                const SizedBox(height: 120),
                const Icon(Icons.folder_open, size: 48, color: Colors.grey),
                const SizedBox(height: 8),
                Center(child: Text(t.noDocuments)),
              ]);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: docs.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final d = docs[i];
                if (d.request) {
                  // The doctor asked you to upload a document — tap to fulfil it.
                  return ListTile(
                    leading: const Icon(Icons.assignment_late_outlined,
                        color: Color(0xFFFFA000)),
                    title: Text(
                      d.note?.isNotEmpty == true
                          ? d.note!
                          : t.docRequested,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(t.docRequestedSub),
                    trailing: TextButton.icon(
                      icon: const Icon(Icons.upload_file, size: 18),
                      label: Text(t.docUpload),
                      onPressed: _uploading ? null : () => _fulfillRequest(d),
                    ),
                    onTap: _uploading ? null : () => _fulfillRequest(d),
                  );
                }
                return ListTile(
                  leading: Icon(_iconFor(d.contentType), color: const Color(secondaryColor)),
                  title: Text(d.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    [
                      d.sharedByPatient ? t.docSharedByYou : t.docSharedByDoctor,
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
