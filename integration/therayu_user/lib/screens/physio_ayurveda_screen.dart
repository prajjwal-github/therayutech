import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_user/blocs/top_doctor/top_doctor_bloc.dart';
import 'package:therayu_user/blocs/top_doctor/top_doctor_event.dart';
import 'package:therayu_user/blocs/top_doctor/top_doctor_state.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/responses/top_doctor_response_model.dart';
import 'package:therayu_user/components/state_views.dart';
import 'package:therayu_user/screens/doctor_details_main_screen.dart';
import 'package:therayu_user/screens/physio_ayurved_components/doctor_list_screen.dart' as finder;
import 'package:therayu_user/services/user_service.dart';
import 'package:therayu_user/utils/colors.dart';
import 'package:therayu_user/utils/constants.dart';
import 'physio_ayurved_components/treatment_tab.dart';

class PhysioAyurvedaScreen extends StatelessWidget {
  const PhysioAyurvedaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => TopDoctorBloc()..add(LoadTopDoctor()),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              t.physioAyurvedaTitle,
              style: const TextStyle(
                fontFamily: "Poppins",
                color: Color(primaryColor),
                fontWeight: FontWeight.w700,
                fontSize: 16,
                letterSpacing: -0.32,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                tooltip: t.findADoctor,
                onPressed: () => Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute(
                      builder: (_) => const finder.DoctorListScreen()),
                ),
              ),
            ],
            bottom: TabBar(
              tabs: [
                Tab(
                  child: Text(
                    t.tabExplore,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Tab(
                  child: Text(
                    t.tabTreatment,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          body: const TabBarView(children: [ExploreTab(), TreatmentTab()]),
        ),
      ),
    );
  }
}

// ================= EXPLORE TAB =================

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  @override
  void initState() {
    super.initState();
  }

  Future<void> _onRefresh() async {
    // Trigger the TopDoctorBloc to load data again
    context.read<TopDoctorBloc>().add(LoadTopDoctor());

    // Wait a bit for the data to load
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- Physiotherapy ----------------
            _sectionHeader(t.servicePhysiotherapy, onSeeAll: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const DoctorListScreen(category: 'Physiotherapy'),
                ),
              );
            }),
            const SizedBox(height: 12),

            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CategoryListCard(
                        icon: Icons.accessibility_new_rounded,
                        title: t.catOrthopedic,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DoctorListScreen(
                                category: "Orthopedic",
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CategoryListCard(
                        icon: Icons.psychology_rounded,
                        title: t.catNeurological,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DoctorListScreen(
                                category: "Neurological",
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CategoryListCard(
                        icon: Icons.child_care_rounded,
                        title: t.catPediatric,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const DoctorListScreen(category: "Pediatric"),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CategoryListCard(
                        icon: Icons.sports_rounded,
                        title: t.catSports,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const DoctorListScreen(category: "Sports"),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ---------------- Ayurveda ----------------
            _sectionHeader(t.catAyurveda, onSeeAll: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const DoctorListScreen(category: 'Ayurveda'),
                ),
              );
            }),
            const SizedBox(height: 12),

            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CategoryListCard(
                        icon: Icons.spa_rounded,
                        iconColor: const Color(0xFF4CAF50),
                        title: t.catPanchkarma,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DoctorListScreen(
                                category: "Panchkarma",
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CategoryListCard(
                        icon: Icons.visibility_rounded,
                        iconColor: const Color(0xFF4CAF50),
                        title: t.catShalakyatantra,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DoctorListScreen(
                                category: "Shalakyatantra",
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CategoryListCard(
                        icon: Icons.child_friendly_rounded,
                        iconColor: const Color(0xFF4CAF50),
                        title: t.catBalroga,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const DoctorListScreen(category: "Balroga"),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CategoryListCard(
                        icon: Icons.female_rounded,
                        iconColor: const Color(0xFF4CAF50),
                        title: t.catStriroga,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const DoctorListScreen(category: "Striroga"),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: CategoryListCard(
                        icon: Icons.self_improvement_rounded,
                        iconColor: const Color(0xFF4CAF50),
                        title: t.catManasikRog,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DoctorListScreen(
                                  category: "Manasik rog"),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),

            _sectionHeader(t.topDoctors),
            BlocBuilder<TopDoctorBloc, TopDoctorState>(
              builder: (context, state) {
                if (state is TopDoctorLoading) {
                  return SizedBox(
                    height: 162,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      itemCount: 4,
                      itemBuilder: (_, _) => _loadingDoctorCard(),
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                    ),
                  );
                }
                if (state is TopDoctorError) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.wifi_off_rounded,
                            color: Colors.grey, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t.doctorsLoadFailed,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                              fontFamily: 'PoppinsRegular',
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () =>
                              context.read<TopDoctorBloc>().add(LoadTopDoctor()),
                          child: Text(
                            t.actionRetry,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(secondaryColor),
                              fontWeight: FontWeight.w600,
                              fontFamily: 'PoppinsRegular',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                if (state is TopDoctorLoaded) {
                  if (state.topDoctorResponse.content.isEmpty) {
                    return Center(child: Text(t.noTopDoctors, style: const TextStyle(color: Colors.grey, fontFamily: 'PoppinsRegular')));
                  }
                  // Show the highest-rated doctors first.
                  final topDoctors =
                      List<TopDoctorModel>.from(state.topDoctorResponse.content)
                        ..sort((a, b) => b.rating.compareTo(a.rating));
                  return Column(
                    children: [
                      SizedBox(
                        height: 170,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: topDoctors.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          padding: EdgeInsets.symmetric(vertical: 16),
                          itemBuilder: (context, index) {
                            final doctor = topDoctors[index];
                            return TopDoctorCard(
                              name: doctor.doctorName,
                              department: doctor.specialty,
                              rating: doctor.rating.toDouble(),
                              imagePath: doctor.profilePic,
                              doctorId: doctor.doctorId,
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }
                return SizedBox.shrink();
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'See All',
                  style: TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(secondaryColor),
                  ),
                ),
                SizedBox(width: 2),
                Icon(Icons.expand_more_rounded,
                    size: 16, color: Color(secondaryColor)),
              ],
            ),
          ),
      ],
    );
  }
}

//
// ================= CATEGORY LIST CARD =================
//

class CategoryListCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const CategoryListCard({
    super.key,
    required this.icon,
    this.iconColor = const Color(activeColor),
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF000000).withAlpha(23),
              blurRadius: 18,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconColor.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(primaryColor),
                  letterSpacing: -0.32,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
          ],
        ),
      ),
    );
  }
}

class DoctorListScreen extends StatefulWidget {
  final String category;

  const DoctorListScreen({super.key, required this.category});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  final _service = UserService();
  List<TopDoctorModel> _doctors = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final response = await _service.getTopDoctors();
      final all = response.content;
      final cat = widget.category.toLowerCase();

      // A doctor's `specialty` is a free-text, comma-separated list using
      // British spellings (e.g. "Orthopaedic physiotherapist,Neuro
      // Physiotherapist"). The Explore tiles use shorter labels, so we match
      // each tile to a set of keyword stems found anywhere in that string.
      const categoryKeywords = <String, List<String>>{
        // Physiotherapy & its sub-specialities
        'physiotherapy': ['physiotherap'],
        'orthopedic': ['ortho'],
        'neurological': ['neuro'],
        'pediatric': ['paediatric', 'pediatric'],
        'sports': ['sport'],
        // Ayurveda & its sub-specialities
        'ayurveda': ['ayurved'],
        'panchkarma': ['panchkarma', 'panchakarma'],
        'shalakyatantra': ['shalakya'],
        'balroga': ['balrog', 'bala roga', 'kaumarbhritya'],
        'striroga': ['striroga', 'stri rog', 'prasuti'],
        'manasik rog': ['manas', 'psychiatr'],
      };
      final keywords = categoryKeywords[cat] ?? [cat];

      final filtered = widget.category.isEmpty
          ? all
          : all.where((d) {
              final s = d.specialty.toLowerCase();
              return keywords.any((k) => s.contains(k));
            }).toList();
      if (mounted) setState(() { _doctors = filtered; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = "Couldn't load doctors. Please try again."; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(primaryColor),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? AppLoading(message: t.findingDoctors)
            : _error != null
                ? AppError(
                    message: t.doctorsLoadConnFailed,
                    onRetry: _load,
                  )
                : _doctors.isEmpty
                    ? AppEmpty(
                        icon: Icons.medical_services_outlined,
                        title: t.noDoctorsFound,
                        subtitle: t.noResultsFor('"${widget.category}"'),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _doctors.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final doc = _doctors[i];
                          return _DoctorCard(
                            doctor: doc,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DoctorDetailsMainScreen(
                                  doctorId: doc.doctorId,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withAlpha(18),
              blurRadius: 18,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(activeColor).withAlpha(30),
                  // Swallow load failures so a bad/expired URL shows the
                  // fallback asset instead of throwing image exceptions.
                  onBackgroundImageError: doctor.profilePic.isNotEmpty
                      ? (_, __) {}
                      : null,
                  backgroundImage: doctor.profilePic.isNotEmpty
                      ? NetworkImage(
                          doctor.profilePic.startsWith('http')
                              ? doctor.profilePic
                              : '${AppConstant.storageBaseUrl}/${doctor.profilePic}',
                        )
                      : const AssetImage('assets/images/doctor_profile_image.png') as ImageProvider,
                ),
                Positioned(
                  bottom: -4,
                  right: -4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(secondaryColor),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star,
                            size: 10, color: Colors.orange),
                        const SizedBox(width: 2),
                        Text(
                          doctor.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.doctorName,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(primaryColor),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 12, color: Color(inactiveColor)),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          doctor.city,
                          style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 11,
                            color: Color(inactiveColor),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _InfoChip(
                          label: AppLocalizations.of(context)
                              .yearsExpShort('${doctor.experience}')),
                      _InfoChip(label: doctor.specialty),
                      _InfoChip(label: '₹${doctor.fee.toStringAsFixed(0)}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded,
                color: Color(inactiveColor)),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;

  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(activeColor).withAlpha(20),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'PoppinsRegular',
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: Color(activeColor),
        ),
      ),
    );
  }
}

class TopDoctorCard extends StatelessWidget {
  final String name;
  final String department;
  final double rating;
  final String imagePath;
  final int doctorId;

  const TopDoctorCard({
    super.key,
    required this.name,
    required this.department,
    required this.rating,
    required this.imagePath,
    required this.doctorId,
  });

  ImageProvider _resolveImage() {
    final url = imagePath.startsWith('http')
        ? imagePath
        : '${AppConstant.storageBaseUrl}/$imagePath';
    return NetworkImage(url);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(
        context,
      ).pushNamed('doctor_details', arguments: doctorId),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 130,
        height: 130,
        padding: const EdgeInsets.only(top: 10, left: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF000000).withAlpha(23),
              blurRadius: 18,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TOP ROW: Image + Rating
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: _resolveImage(),
                  onBackgroundImageError: (exception, stackTrace) {
                    debugPrint("Error fetching image : $exception");
                  },
                ),
                // show rating only if it is greater than 0
                rating == 0
                    ? SizedBox()
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(secondaryColor),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(14),
                            bottomLeft: Radius.circular(14),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 12,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              rating.toString(),
                              style: const TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
              ],
            ),

            const SizedBox(height: 4),

            // Doctor Name
            Text(
              AppLocalizations.of(context).doctorNamed(name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 13,
                color: Color(primaryColor),
                fontWeight: FontWeight.w400,
                letterSpacing: -0.32,
              ),
            ),

            const SizedBox(height: 2),

            // Department
            Text(
              department,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(inactiveColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _loadingDoctorCard() {
  return Container(
    width: 130,
    height: 130,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      color: const Color(inactiveColor).withAlpha(40),
    ),
  );
}
