import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_user/components/state_views.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/responses/top_doctor_response_model.dart';
import 'package:therayu_user/screens/doctor_details_main_screen.dart';
import 'package:therayu_user/services/user_service.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/constants.dart';

class DoctorListScreen extends StatefulWidget {
  /// Optional specialty filter. Empty = show all doctors (general "Find a Doctor").
  final String category;

  const DoctorListScreen({super.key, this.category = ''});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  final _service = UserService();
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  static const _storage = FlutterSecureStorage();
  static const _recentKey = 'recent_doctor_ids';
  static const _pageSize = 20;
  List<TopDoctorModel> _doctors = [];
  List<int> _recentIds = [];
  String _query = '';
  bool _loading = true;
  String? _error;
  // Pagination: load the next page as the list nears the bottom, so the screen
  // scales to any number of doctors instead of a single capped fetch.
  int _page = 0;
  bool _hasMore = true;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadRecent();
    _fetchDoctors();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final threshold = _scrollCtrl.position.maxScrollExtent - 400;
    if (_scrollCtrl.position.pixels >= threshold) _loadMore();
  }

  Future<void> _loadRecent() async {
    final raw = await _storage.read(key: _recentKey);
    if (raw == null || raw.isEmpty) return;
    final ids = raw
        .split(',')
        .map((e) => int.tryParse(e))
        .whereType<int>()
        .toList();
    if (mounted) setState(() => _recentIds = ids);
  }

  Future<void> _saveRecent(int doctorId) async {
    final updated = [doctorId, ..._recentIds.where((id) => id != doctorId)]
        .take(10)
        .toList();
    _recentIds = updated;
    await _storage.write(key: _recentKey, value: updated.join(','));
  }

  /// Recently-viewed doctors that are present in the loaded list, in order.
  List<TopDoctorModel> get _recentDoctors {
    final byId = {for (final d in _doctors) d.doctorId: d};
    return _recentIds
        .map((id) => byId[id])
        .whereType<TopDoctorModel>()
        .toList();
  }

  void _openDoctor(TopDoctorModel doctor) {
    _saveRecent(doctor.doctorId);
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => DoctorDetailsMainScreen(doctorId: doctor.doctorId),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  /// Live filter by doctor name, specialty, or city.
  List<TopDoctorModel> get _visibleDoctors {
    if (_query.trim().isEmpty) return _doctors;
    final q = _query.toLowerCase().trim();
    return _doctors
        .where((d) =>
            d.doctorName.toLowerCase().contains(q) ||
            d.specialty.toLowerCase().contains(q) ||
            d.city.toLowerCase().contains(q))
        .toList();
  }

  /// Keep only doctors matching the screen's category (fuzzy, both directions)
  /// so category screens still work while the base list is fetched server-side.
  List<TopDoctorModel> _applyCategory(List<TopDoctorModel> input) {
    if (widget.category.isEmpty) return input;
    final cat = widget.category.toLowerCase();
    return input
        .where((d) =>
            d.specialty.toLowerCase().contains(cat) ||
            cat.contains(d.specialty.toLowerCase()))
        .toList();
  }

  /// Load the first page (also used by pull-to-refresh).
  Future<void> _fetchDoctors() async {
    setState(() {
      _loading = true;
      _error = null;
      _page = 0;
      _hasMore = true;
      _doctors = [];
    });
    try {
      final result =
          await _service.getDoctorsPage(page: 0, limit: _pageSize);
      if (mounted) {
        setState(() {
          _doctors = _applyCategory(result.content);
          _hasMore = !result.last;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  /// Fetch the next page and append it (infinite scroll).
  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _loading) return;
    setState(() => _loadingMore = true);
    try {
      final next = _page + 1;
      final result =
          await _service.getDoctorsPage(page: next, limit: _pageSize);
      if (mounted) {
        setState(() {
          _page = next;
          _doctors = [..._doctors, ..._applyCategory(result.content)];
          _hasMore = !result.last;
          _loadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category.isEmpty ? t.findADoctorTitle : widget.category,
          style: const TextStyle(fontFamily: 'PoppinsRegular', fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchDoctors,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _query = v),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: t.searchDoctorsHint,
          hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _query = '');
                  },
                ),
          filled: true,
          fillColor: const Color(0xFFF5F5F5),
          contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final t = AppLocalizations.of(context);
    if (_loading) {
      return AppLoading(message: t.findingDoctors);
    }
    if (_error != null) {
      return AppError(
        message: t.doctorsLoadConnFailed,
        onRetry: _fetchDoctors,
      );
    }
    final visible = _visibleDoctors;
    if (visible.isEmpty) {
      final label = _query.trim().isNotEmpty
          ? '"${_query.trim()}"'
          : (widget.category.isEmpty ? t.findADoctorTitle : '"${widget.category}"');
      return AppEmpty(
        icon: Icons.search_off_rounded,
        title: t.noDoctorsFound,
        subtitle: t.noResultsFor(label),
      );
    }
    // Show "Recently Viewed" only when browsing (no active search).
    final recent = _query.trim().isEmpty ? _recentDoctors : <TopDoctorModel>[];
    return RefreshIndicator(
      onRefresh: _fetchDoctors,
      child: ListView(
        controller: _scrollCtrl,
        padding: const EdgeInsets.all(16),
        children: [
          if (recent.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 2),
              child: Text(
                t.recentlyViewed,
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Color(primaryColor),
                ),
              ),
            ),
            ...recent.map((d) => _DoctorCard(doctor: d, onTap: () => _openDoctor(d))),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 2),
              child: Text(
                t.allDoctors,
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Color(primaryColor),
                ),
              ),
            ),
          ],
          ...visible.map((d) => _DoctorCard(doctor: d, onTap: () => _openDoctor(d))),
          // Infinite-scroll footer: spinner while the next page loads.
          if (_loadingMore && _query.trim().isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final TopDoctorModel doctor;
  final VoidCallback onTap;

  const _DoctorCard({required this.doctor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(primaryColor).withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _avatar(),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctor.doctorName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(primaryColor),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            doctor.specialty,
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(secondaryColor),
                            ),
                          ),
                          if (doctor.city.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined,
                                    size: 13, color: Color(inactiveColor)),
                                const SizedBox(width: 2),
                                Expanded(
                                  child: Text(
                                    doctor.city,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'PoppinsRegular',
                                      fontSize: 11,
                                      color: Color(inactiveColor),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${doctor.fee.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(primaryColor),
                          ),
                        ),
                        Text(
                          t.perVisit,
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 10,
                            color: Color(inactiveColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _InfoChip(
                      icon: Icons.workspace_premium_outlined,
                      label: t.yearsExpShort('${doctor.experience}'),
                    ),
                    const SizedBox(width: 8),
                    _InfoChip(
                      icon: Icons.star_rounded,
                      label: doctor.rating.toStringAsFixed(1),
                      iconColor: const Color(0xFFFFA000),
                    ),
                    const Spacer(),
                    // Website-style "Book" pill CTA.
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(secondaryColor),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            t.actionBook,
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward_rounded,
                              size: 14, color: Colors.white),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatar() {
    final hasPic = doctor.profilePic.isNotEmpty;
    final url = hasPic
        ? (doctor.profilePic.startsWith('http')
            ? doctor.profilePic
            : '${AppConstant.storageBaseUrl}/${doctor.profilePic}')
        : null;
    const fallback = Icon(Icons.person, size: 32, color: Color(secondaryColor));
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(secondaryColor).withValues(alpha: 0.10),
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.cover,
              // Bad/expired URLs fall back to the icon instead of throwing.
              errorBuilder: (_, __, ___) => fallback,
              loadingBuilder: (ctx, child, progress) =>
                  progress == null ? child : fallback,
            ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? iconColor;

  const _InfoChip({required this.icon, required this.label, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F5F7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: iconColor ?? const Color(inactiveColor)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}
