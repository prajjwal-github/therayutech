import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/services/file_pick.dart';
import 'package:therayu_user/utils/colors.dart';

/// Patient self-uploaded progress photos, shown newest-first in a grid so they
/// can see their recovery over time. Stored as reports (category PROGRESS_PHOTO).
class ProgressPhotosScreen extends StatefulWidget {
  const ProgressPhotosScreen({super.key});

  @override
  State<ProgressPhotosScreen> createState() => _ProgressPhotosScreenState();
}

class _ProgressPhotosScreenState extends State<ProgressPhotosScreen> {
  final _api = ApiService();
  late Future<List<Map<String, dynamic>>> _future;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final userId = await _api.currentUserId();
    if (userId == null) return [];
    final reports = await _api.getReports(userId);
    return reports
        .where((r) =>
            (r['documentCategory'] ?? '').toString().toUpperCase() ==
                'PROGRESS_PHOTO' &&
            (r['documentUrl'] ?? '').toString().isNotEmpty)
        .toList();
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _addPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: Color(secondaryColor)),
              title: const Text('Take photo',
                  style: TextStyle(fontFamily: 'PoppinsRegular')),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: Color(secondaryColor)),
              title: const Text('Choose from gallery',
                  style: TextStyle(fontFamily: 'PoppinsRegular')),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked =
        await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (picked == null) return;

    setState(() => _uploading = true);
    try {
      final userId = await _api.currentUserId();
      if (userId == null) throw Exception('Not logged in');
      await _api.uploadReport(
        userId: userId,
        // fromXFile reads the bytes on the web, where XFile.path is a blob:
        // URL that the multipart upload cannot open.
        file: await PickedUpload.fromXFile(picked),
        reportName: 'Progress photo',
        category: 'PROGRESS_PHOTO',
        type: 'Progress Photo',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              backgroundColor: Color(secondaryColor),
              content: Text('Progress photo saved')),
        );
        _reload();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't upload. Try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text('Progress Photos',
            style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Color(primaryColor))),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(secondaryColor),
        onPressed: _uploading ? null : _addPhoto,
        icon: _uploading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : const Icon(Icons.add_a_photo, color: Colors.white),
        label: const Text('Add photo', style: TextStyle(color: Colors.white)),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final photos = snap.data ?? [];
          if (photos.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 140),
              Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No progress photos yet.\nAdd photos over time to see how '
                    'far you\'ve come.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'PoppinsRegular', color: Color(0xFF939393)),
                  ),
                ),
              ),
            ]);
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemCount: photos.length,
            itemBuilder: (context, i) => _photoTile(photos[i]),
          );
        },
      ),
    );
  }

  Widget _photoTile(Map<String, dynamic> r) {
    final url = (r['documentUrl'] ?? '').toString();
    final date = (r['reportDate'] ?? '').toString();
    return GestureDetector(
      onTap: () => showDialog(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: Colors.transparent,
          child: InteractiveViewer(
            child: Image.network(url, fit: BoxFit.contain),
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.broken_image_outlined,
                          color: Colors.grey),
                    )),
            if (date.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: Colors.black.withValues(alpha: 0.45),
                  child: Text(
                    date.length >= 10 ? date.substring(0, 10) : date,
                    style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 11,
                        color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
