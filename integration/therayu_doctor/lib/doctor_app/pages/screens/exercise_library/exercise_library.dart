import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/exercise_library/exercise_library_state.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/exercise_details.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/exercise_library/exercise_library_meditation.dart';
import 'package:therayu_doctor/doctor_app/models/exercise/exercise_model.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/utils/images.dart';

class ExerciseLibraryPage extends StatefulWidget {
  /// CR8: separates the two purposes of this screen.
  /// - `browseOnly` (Exercise Gallery): read-only reference — tap to view an
  ///   exercise, no selection/prescribe footer.
  /// - default (Assessment Prescribe): select exercises → routine → assign.
  final bool browseOnly;

  const ExerciseLibraryPage({super.key, this.browseOnly = false});

  @override
  State<ExerciseLibraryPage> createState() => _ExerciseLibraryPageState();
}

class _ExerciseLibraryPageState extends State<ExerciseLibraryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _tabIndex = 0;
  bool _mineOnly = false;
  int selectedBodyPartIndex = 0;
  // Show exercises for the doctor's own discipline (CR #30). Legacy exercises
  // (no discipline set) are always shown.
  String _doctorDiscipline = 'PHYSIO';

  List<ExerciseModel> _forDiscipline(List<ExerciseModel> all) => all
      .where((e) => e.discipline == null || e.discipline == _doctorDiscipline)
      .toList();
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> bodyParts = [
    {"asset-path": "assets/icons/head_neck.svg", "label": "Head / Neck"},
    {"asset-path": "assets/icons/shoulder.svg", "label": "Shoulder"},
    {"asset-path": "assets/icons/hand.svg", "label": "Hand / Wrist"},
    {"asset-path": "assets/icons/thoraric.svg", "label": "Thoracic"},
    {"asset-path": "assets/icons/hip.svg", "label": "Hip / Pelvic"},
    {"asset-path": "assets/icons/knee.svg", "label": "Knee"},
    {"asset-path": "assets/icons/spine.svg", "label": "Spine"},
  ];

  int selectedCategoryIndex = 0;
  final List<String> categories = const [
    "All",
    "Orthopedic",
    "Neurological",
    "Pediatric",
    "Sports",
    "Women's Health",
    "Geriatric",
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _tabIndex = _tabController.index);
      }
    });
    context.read<ExerciseLibraryBloc>().add(LoadExercisesEvent());
    context.read<ExerciseLibraryBloc>().add(LoadMeditationsEvent());
    _loadDoctorDiscipline();
  }

  Future<void> _loadDoctorDiscipline() async {
    final spec = (await AuthService.getDoctorSpecialisation() ?? '');
    final qual = (await AuthService.getDoctorQualification() ?? '');
    final p = '$spec $qual'.toLowerCase();
    if (p.contains('bams') || p.contains('ayurved')) {
      if (mounted) setState(() => _doctorDiscipline = 'AYURVEDIC');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        context.read<ExerciseLibraryBloc>().add(SearchExercisesEvent(''));
      }
    });
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter by Category',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.asMap().entries.map((entry) {
                final i = entry.key;
                final label = entry.value;
                final selected = i == selectedCategoryIndex;
                return FilterChip(
                  label: Text(label),
                  selected: selected,
                  selectedColor: const Color(0xFF3FA5B1).withValues(alpha: 0.2),
                  checkmarkColor: const Color(0xFF3FA5B1),
                  onSelected: (_) {
                    setState(() => selectedCategoryIndex = i);
                    context.read<ExerciseLibraryBloc>().add(
                      FilterExercisesByCategoryEvent(i == 0 ? null : label),
                    );
                    Navigator.of(context).pop();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: _isSearching
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search exercises…',
                    border: InputBorder.none,
                  ),
                  onChanged: (q) => context
                      .read<ExerciseLibraryBloc>()
                      .add(SearchExercisesEvent(q)),
                )
              : Text(
                  widget.browseOnly ? "Exercise Gallery" : "Assessment Prescribe",
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
          actions: [
            // All / My exercises toggle (exercise tab only).
            if (!_isSearching && _tabIndex == 0)
              IconButton(
                tooltip: _mineOnly ? 'Showing my exercises' : 'Showing all',
                icon: Icon(_mineOnly ? Icons.person : Icons.people_outline,
                    color: _mineOnly ? const Color(0xfb3FA5B1) : null),
                onPressed: () {
                  setState(() => _mineOnly = !_mineOnly);
                  context
                      .read<ExerciseLibraryBloc>()
                      .add(LoadExercisesEvent(mine: _mineOnly));
                },
              ),
            IconButton(
              icon: Icon(_isSearching ? Icons.close : Icons.search),
              onPressed: _toggleSearch,
            ),
            if (!_isSearching)
              IconButton(
                icon: SvgPicture.asset('assets/icons/filter_filled.svg'),
                onPressed: () => _showFilterSheet(context),
              ),
            if (!_isSearching)
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () async {
                  final route = _tabIndex == 0
                      ? 'create_physio_exercise'
                      : 'create_custom_exercise';
                  final navigator = Navigator.of(context);
                  final bloc = context.read<ExerciseLibraryBloc>();
                  final created = await navigator.pushNamed(route);
                  if (created == true && mounted) {
                    bloc.add(LoadExercisesEvent(mine: _mineOnly));
                  }
                },
              ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(62),
            child: Column(
              children: [
                const Divider(),
                TabBar(
                  controller: _tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: const UnderlineTabIndicator(
                    borderSide: BorderSide(width: 2, color: Color(0xfb3FA5B1)),
                  ),
                  overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                  labelPadding: const EdgeInsets.symmetric(vertical: 5.0),
                  tabs: [_buildText("Exercise"), _buildText("Meditation")],
                ),
              ],
            ),
          ),
        ),
        body: BlocBuilder<ExerciseLibraryBloc, ExerciseLibraryState>(
          builder: (context, state) {
            return Stack(
              children: [
                TabBarView(
                  controller: _tabController,
                  children: [
                    Row(
                      children: [
                        // Left Sidebar
                        Container(
                          width: 102,
                          decoration: const BoxDecoration(color: Colors.white),
                          child: ListView.builder(
                            itemCount: bodyParts.length,
                            itemBuilder: (context, index) {
                              final part = bodyParts[index];
                              return GestureDetector(
                                onTap: () {
                                  setState(() => selectedBodyPartIndex = index);
                                  context.read<ExerciseLibraryBloc>().add(
                                    FilterExercisesByBodyPartEvent(
                                      index == 0 ? null : part["label"] as String,
                                    ),
                                  );
                                },
                                child: BodyPartItem(
                                  svgAsset: part["asset-path"],
                                  label: part["label"],
                                  selected: index == selectedBodyPartIndex,
                                ),
                              );
                            },
                          ),
                        ),

                        // Main Content
                        Expanded(
                          child: Container(
                            color: Colors.grey.shade100,
                            child: Column(
                              children: [
                                // Category Chips
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 7),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: List.generate(
                                        categories.length,
                                        (index) => CategoryChip(
                                          label: categories[index],
                                          selected: index == selectedCategoryIndex,
                                          onSelected: (_) {
                                            setState(() => selectedCategoryIndex = index);
                                            context.read<ExerciseLibraryBloc>().add(
                                              FilterExercisesByCategoryEvent(
                                                index == 0 ? null : categories[index],
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                // Grid
                                Expanded(
                                  child: state.isExercisesLoading
                                      ? const Center(child: CircularProgressIndicator())
                                      : state.error != null
                                          ? Center(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 40),
                                                  const SizedBox(height: 12),
                                                  const Text(
                                                    "Couldn't load exercises. Please try again.",
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(color: Colors.grey, fontFamily: 'Poppins', fontSize: 13),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  TextButton(
                                                    onPressed: () => context.read<ExerciseLibraryBloc>().add(LoadExercisesEvent()),
                                                    child: const Text('Retry'),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : state.filteredExercises.isEmpty
                                          ? const Center(child: Text("No exercises found", style: TextStyle(color: Colors.grey, fontFamily: 'Poppins')))
                                          : GridView.builder(
                                              padding: const EdgeInsets.only(left: 6, right: 6),
                                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                childAspectRatio: 1.5,
                                                crossAxisSpacing: 2,
                                                mainAxisSpacing: 2,
                                              ),
                                              itemCount: _forDiscipline(state.filteredExercises).length,
                                              itemBuilder: (context, index) {
                                                final exercise = _forDiscipline(state.filteredExercises)[index];
                                                final id = 'exercise:${exercise.id}';
                                                final isSelected = state.selectedExerciseIds.contains(id);
                                                return ExerciseCard(
                                                  title: exercise.name,
                                                  duration: exercise.durationLabel,
                                                  reps: exercise.repsLabel,
                                                  imageUrl: exercise.imageUrl,
                                                  selected: isSelected,
                                                  onToggleSelected: () {
                                                    context.read<ExerciseLibraryBloc>().add(
                                                      ToggleExerciseSelectionEvent(id),
                                                    );
                                                  },
                                                  onInfoTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (_) => ExerciseDetails(exercise: exercise),
                                                      ),
                                                    );
                                                  },
                                                  flexCount: 1,
                                                );
                                              },
                                            ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Meditation Tab
                    ExerciseLibraryMeditation(),
                  ],
                ),

                // Selected bar — CR8: only in Assessment Prescribe mode. The
                // Exercise Gallery is a read-only reference, no prescribing.
                if (!widget.browseOnly && state.selectedExerciseIds.isNotEmpty)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: SafeArea(
                      child: Material(
                        color: const Color(0xfb0A3547),
                        elevation: 6,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Text(
                                '[ ${state.selectedExerciseIds.length} ] Items Added',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: "Poppins",
                                  color: Colors.white,
                                ),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: () {
                                  Navigator.of(context).pushNamed('final_routine');
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                                ),
                                icon: const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.white),
                                iconAlignment: IconAlignment.end,
                                label: const Text(
                                  "VIEW ROUTINE",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: "Poppins",
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
    );
  }
}

/// Body Part Sidebar Item
class BodyPartItem extends StatelessWidget {
  final String svgAsset;
  final String label;
  final bool selected;

  const BodyPartItem({
    super.key,
    required this.svgAsset,
    required this.label,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    const selectedColor = Color(0xfb3FA5B1);
    const unselectedColor = Color(0xfb0A3547);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? Colors.teal.shade50 : Colors.transparent,
            ),
            child: Center(
              child: SvgPicture.asset(
                svgAsset,
                width: 40,
                height: 40,
                colorFilter: ColorFilter.mode(
                  selected ? selectedColor : unselectedColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontFamily: "Poppins",
              fontWeight: FontWeight.w500,
              color: Color(0xfb0A3547),
            ),
          ),
        ],
      ),
    );
  }
}

/// Category Chip
class CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  const CategoryChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            fontFamily: "Poppins",
            color: selected ? Colors.white : const Color(0xfb0A3547),
          ),
        ),
        selected: selected,
        onSelected: onSelected,
        showCheckmark: false,
        selectedColor: const Color(0xfb3FA5B1),
        backgroundColor: const Color.fromRGBO(63, 165, 177, 0.1),
        shape: const StadiumBorder(side: BorderSide(color: Color(0xfb3FA5B1))),
      ),
    );
  }
}

/// Exercise Card — used in both Exercise and Meditation tabs
class ExerciseCard extends StatelessWidget {
  final String title;
  final String duration;
  final String? reps;
  final String? imageUrl;
  final bool selected;
  final VoidCallback onToggleSelected;
  final VoidCallback? onInfoTap;
  final int flexCount;

  const ExerciseCard({
    super.key,
    required this.title,
    required this.duration,
    this.reps,
    this.imageUrl,
    required this.selected,
    required this.onToggleSelected,
    this.onInfoTap,
    required this.flexCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double baseWidth = 160.0;
            final double scaleFactor = (constraints.maxWidth / baseWidth).clamp(0.7, 1.2);
            final double horizontalPadding = (4.0 * scaleFactor).clamp(2.0, 8.0);
            final double verticalPadding = (4.0 * scaleFactor).clamp(2.0, 6.0);
            final double checkboxSize = (16.0 * scaleFactor).clamp(16.0, 20.0);
            final double iconSize = (10.0 * scaleFactor).clamp(8.0, 14.0);
            final double titleFontSize = (10.0 * scaleFactor).clamp(8.0, 12.0);
            final double statFontSize = (8.0 * scaleFactor).clamp(7.0, 10.0);
            final double infoButtonSize = (12.0 * scaleFactor).clamp(10.0, 16.0);
            final double spacing = (4.0 * scaleFactor).clamp(2.0, 6.0);

            final titleStyle = TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: titleFontSize,
              fontFamily: "Poppins",
              color: Colors.white,
            );
            final statTextStyle = TextStyle(
              fontFamily: "Poppins",
              fontSize: statFontSize,
              fontWeight: FontWeight.w300,
              color: Colors.white,
            );

            final bool isNetwork = imageUrl != null && imageUrl!.startsWith('http');

            return Stack(
              children: [
                Positioned.fill(
                  child: isNetwork
                      ? Image.network(
                          imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.asset(
                            ExerciseLibrary.exerciseLibraryBg,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(
                          ExerciseLibrary.exerciseLibraryBg,
                          fit: BoxFit.cover,
                        ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
                        stops: const [0.4, 1.0],
                      ),
                    ),
                  ),
                ),
                // Checkbox
                Positioned(
                  top: 4,
                  right: 4,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: onToggleSelected,
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          selected ? Icons.check_box : Icons.check_box_outline_blank_outlined,
                          color: selected ? Colors.amber.shade400 : Colors.white,
                          size: checkboxSize,
                        ),
                      ),
                    ),
                  ),
                ),
                // Bottom content
                Positioned(
                  left: horizontalPadding,
                  right: horizontalPadding,
                  bottom: verticalPadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: titleStyle),
                      SizedBox(height: spacing),
                      Row(
                        children: [
                          if (duration.isNotEmpty)
                            Flexible(
                              flex: 2,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SvgPicture.asset(
                                    "assets/icons/exercise_time.svg",
                                    width: iconSize,
                                    height: iconSize,
                                    colorFilter: const ColorFilter.mode(Colors.amber, BlendMode.srcIn),
                                  ),
                                  SizedBox(width: spacing * 0.5),
                                  Flexible(child: Text(duration, style: statTextStyle, overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                            ),
                          if (reps != null && reps!.isNotEmpty) ...[
                            SizedBox(width: spacing),
                            Flexible(
                              flex: 2,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SvgPicture.asset(
                                    "assets/icons/reps_count.svg",
                                    width: iconSize,
                                    height: iconSize,
                                    colorFilter: const ColorFilter.mode(Colors.amber, BlendMode.srcIn),
                                  ),
                                  SizedBox(width: spacing * 0.5),
                                  Flexible(child: Text(reps!, style: statTextStyle, overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                            ),
                          ],
                          Spacer(flex: flexCount),
                          Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              onTap: onInfoTap,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: EdgeInsets.all(spacing * 0.5),
                                child: Icon(Icons.info_outline, size: infoButtonSize, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

Widget _buildText(String value) {
  return Text(
    value,
    style: const TextStyle(
      color: Color(0xfb0A3547),
      fontWeight: FontWeight.w700,
      fontSize: 14,
      fontFamily: "Poppins",
    ),
  );
}
