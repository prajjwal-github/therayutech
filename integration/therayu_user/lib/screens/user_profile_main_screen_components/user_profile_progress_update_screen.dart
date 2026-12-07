import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_bloc.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_event.dart';
import 'package:therayu_user/blocs/user_profile/user_profile_state.dart';
import 'package:therayu_user/components/loading_state/loading_summary.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/user_profile/progress_model.dart';
import 'package:therayu_user/utils/colors.dart';

class UserProfileProgressUpdateScreen extends StatelessWidget {
  final bool isLoading;
  final ProgressModel? progressModel;
  const UserProfileProgressUpdateScreen({
    super.key,
    this.isLoading = true,
    required this.progressModel,
  });

  void _showLogProgressSheet(BuildContext context) {
    final bloc = context.read<UserProfileBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _LogProgressSheet(bloc: bloc),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 20,
                width: 160,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              _loadingProgressGrids(2, 174 / 80),
              const SizedBox(height: 16),
              Container(
                height: 20,
                width: 160,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              _loadingProgressGrids(4, 174 / 62),
              const SizedBox(height: 16),
              Container(
                height: 20,
                width: 160,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              _loadingProgressGrids(2, 168 / 100),
              const SizedBox(height: 16),
              _buildCommonCard(child: LoadingSummary(count: 1)),
              const SizedBox(height: 8),
              _buildCommonCard(child: LoadingSummary(count: 1)),
              const SizedBox(height: 16),
              Container(
                height: 20,
                width: 160,
                decoration: BoxDecoration(
                  color: const Color(inactiveColor).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              _loadingProgressGrids(2, 168 / 100),
              const SizedBox(height: 16),
              _buildCommonCard(child: LoadingSummary(count: 1)),
              const SizedBox(height: 8),
              _buildCommonCard(child: LoadingSummary(count: 1)),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    }

    final t = AppLocalizations.of(context);
    if (progressModel == null) {
      return Center(child: Text(t.noUserData));
    }

    return _buildBody(t);
  }

  /// CR12 / Figma: Pain Level Chart — simple bars over dates, drawn without a
  /// chart package. Pain is 0-10; shorter bar = less pain (improvement).
  Widget _buildPainLevelChart(AppLocalizations t) {
    final series = progressModel!.painSeries;
    const maxPain = 10.0;
    final barColors = [
      const Color(0xFF3FA5B1),
      const Color(0xFFEDB13F),
      const Color(0xFF6C8AE4),
      const Color(0xFFE47C7C),
      const Color(0xFF7DC77D),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Color(0x120A3547), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.painLevelChart,
              style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Color(primaryColor))),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(series.length, (i) {
                final p = series[i];
                final frac = (p.pain.clamp(0, 10)) / maxPain;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${p.pain}',
                          style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0A3547))),
                      const SizedBox(height: 4),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        height: (frac * 100).clamp(4, 100),
                        decoration: BoxDecoration(
                          color: barColors[i % barColors.length],
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _shortDate(p.date),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontFamily: 'PoppinsRegular',
                            fontSize: 9,
                            color: Color(0xFF939393)),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  /// yyyy-MM-dd → "dd MMM"
  String _shortDate(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final m = int.tryParse(parts[1]) ?? 0;
    return '${parts[2]} ${m >= 1 && m <= 12 ? months[m] : ''}'.trim();
  }

  Widget _buildBody(AppLocalizations t) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            _buildProgressTrackingSection(t),
            const SizedBox(height: 8),
            _buildOverallProgressSection(t),
            const SizedBox(height: 8),
            _buildCurrentProgressSection(t),
            const SizedBox(height: 8),
            // Real values from the patient's progress record. Rows with no
            // data are hidden rather than showing placeholder text.
            if (progressModel!.progress.isNotEmpty) ...[
              _buildProgressInfoSection(
                key: t.progProgress,
                value: progressModel!.progress,
              ),
              const SizedBox(height: 8),
            ],
            if (progressModel!.functionActivity.isNotEmpty) ...[
              _buildProgressInfoSection(
                key: t.functionActivity,
                value: progressModel!.functionActivity,
              ),
              const SizedBox(height: 8),
            ],
            _buildLastWeekProgressSection(t),
            const SizedBox(height: 8),
            if (progressModel!.focus.isNotEmpty) ...[
              _buildProgressInfoSection(
                key: t.focus,
                value: progressModel!.focus,
              ),
              const SizedBox(height: 8),
            ],
            if (progressModel!.improvement.isNotEmpty) ...[
              _buildProgressInfoSection(
                key: t.improvement,
                value: progressModel!.improvement,
              ),
              const SizedBox(height: 8),
            ],
            // CR12 / Figma: Pain Level Chart from the pain series.
            if (progressModel!.painSeries.isNotEmpty) ...[
              _buildPainLevelChart(t),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 12),
            Builder(
              builder: (ctx) => SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showLogProgressSheet(ctx),
                  icon: const Icon(Icons.add_chart),
                  label: Text(
                    t.logTodaysProgress,
                    style: const TextStyle(fontFamily: 'PoppinsRegular', fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(primaryColor),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressInfoSection({
    required String key,
    required String value,
  }) {
    return _buildCommonCard(
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "$key: ",
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(0xFF797373),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressTrackingSection(AppLocalizations t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/icons/user_profile_page_icons/progress_graph_icon.svg',
              height: 20,
              width: 16,
              colorFilter: ColorFilter.mode(
                Color(secondaryColor),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              t.progressTracking,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          crossAxisCount: 2,
          childAspectRatio: 174 / 80,
          crossAxisSpacing: 8,
          children: [
            _buildProgressKeyValueCard(
              key: t.exerciseAllotted,
              value: "${progressModel!.exerciseAllotted}",
            ),
            _buildProgressKeyValueCard(
              key: t.progExerciseDone,
              value: "${progressModel!.exerciseDone}",
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverallProgressSection(AppLocalizations t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.overallProgress,
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
          ),
        ),
        GridView.count(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          crossAxisCount: 2,
          childAspectRatio: 174 / 80,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          children: [
            _buildOverallProgressKeyValueCard(
              key: t.painReduced,
              pastValue: "${progressModel!.pastPain}",
              presentValue: "${progressModel!.presentPain}",
            ),
            _buildOverallProgressKeyValueCard(
              key: t.mobilityImproved,
              pastValue: "${(progressModel!.pastMobility * 100).toInt()}%",
              presentValue:
                  "${(progressModel!.presentMobility * 100).toInt()}%",
            ),
            _buildOverallProgressKeyValueCard(
              key: t.forwardBend,
              pastValue: "${progressModel!.pastForwardBend}°",
              presentValue:
                  "+${progressModel!.presentForwardBend - progressModel!.pastForwardBend}°",
            ),
            _buildOverallProgressKeyValueCard(
              key: t.backwardBend,
              pastValue: "${progressModel!.pastBackwardBend}°",
              presentValue:
                  "+${progressModel!.presentBackwardBend - progressModel!.pastBackwardBend}°",
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrentProgressSection(AppLocalizations t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.currentProgress,
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
          ),
        ),
        const SizedBox(height: 8),
        GridView.count(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          crossAxisCount: 2,
          childAspectRatio: 168 / 100,
          crossAxisSpacing: 8,
          children: [
            _commonPercentIndicatorCard(
              title: t.painLevel,
              // Pain is a 0-10 scale (Figma "6 of 10"), not present/past.
              valueInPercent:
                  (progressModel!.presentPain / 10).clamp(0.0, 1.0),
              subTitle: t.xOfTen("${progressModel!.presentPain}"),
              foregroundColor: Color(activeColor),
              backgroundColor: Color(activeColor).withAlpha(90),
            ),
            _commonPercentIndicatorCard(
              title: t.mobility,
              valueInPercent:
                  progressModel!.presentMobility.clamp(0.0, 1.0),
              subTitle:
                  "${(progressModel!.presentMobility * 100).toStringAsFixed(0)}%",
              foregroundColor: Color(secondaryColor),
              backgroundColor: Color(secondaryColor).withAlpha(90),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLastWeekProgressSection(AppLocalizations t) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              t.lastWeek,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.32,
              ),
            ),
            Text(
              t.previousVisit,
              style: const TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(0xFF939393),
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          crossAxisCount: 2,
          childAspectRatio: 168 / 100,
          crossAxisSpacing: 8,
          children: [
            _commonPercentIndicatorCard(
              title: t.painLevel,
              valueInPercent: (progressModel!.pastPain / 10).clamp(0.0, 1.0),
              subTitle: t.xOfTen("${progressModel!.pastPain}"),
              foregroundColor: Color(activeColor),
              backgroundColor: Color(activeColor).withAlpha(90),
            ),
            _commonPercentIndicatorCard(
              title: t.mobility,
              valueInPercent: progressModel!.pastMobility,
              subTitle: "${(progressModel!.pastMobility * 100).toInt()}%",
              foregroundColor: Color(secondaryColor),
              backgroundColor: Color(secondaryColor).withAlpha(90),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressKeyValueCard({
    required String key,
    required String value,
  }) {
    return _buildCommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            key,
            style: TextStyle(
              fontFamily: "PoppinsRegular",
              color: Color(0xFF5A5A5A),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.32,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: "PoppinsRegular",
              color: Color(primaryColor),
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallProgressKeyValueCard({
    required String key,
    required String pastValue,
    required String presentValue,
  }) {
    return _buildCommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            key,
            style: TextStyle(
              fontFamily: "PoppinsRegular",
              color: Color(0xFF5A5A5A),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.32,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                pastValue,
                style: TextStyle(
                  fontFamily: "PoppinsRegular",
                  color: Color(primaryColor),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.32,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded),
              const SizedBox(width: 8),
              Text(
                presentValue,
                style: TextStyle(
                  fontFamily: "PoppinsRegular",
                  color: Color(primaryColor),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.32,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _commonPercentIndicatorCard({
    required String title,
    required double valueInPercent,
    required String subTitle,
    required Color foregroundColor,
    required Color backgroundColor,
  }) {
    return _buildCommonCard(
      child: Row(
        children: [
          CircularPercentIndicator(
            radius: 32,
            percent: valueInPercent,
            center: Text(
              subTitle,
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: Color(primaryColor),
                fontSize: 12,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.32,
              ),
            ),
            backgroundColor: backgroundColor,
            progressColor: foregroundColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: "PoppinsRegular",
                color: foregroundColor,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommonCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 18,
            spreadRadius: 0,
            color: const Color(primaryColor).withAlpha(25),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _loadingProgressGrids(int count, double aspectRatio) {
    return GridView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: aspectRatio,
      ),
      itemCount: count,
      itemBuilder: (_, _) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(inactiveColor).withAlpha(40),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      },
    );
  }
}

class _LogProgressSheet extends StatefulWidget {
  final UserProfileBloc bloc;
  const _LogProgressSheet({required this.bloc});

  @override
  State<_LogProgressSheet> createState() => _LogProgressSheetState();
}

class _LogProgressSheetState extends State<_LogProgressSheet> {
  int _painLevel = 5;
  String? _mobility;
  final _notesCtrl = TextEditingController();
  bool _submitting = false;

  final _mobilityOptions = ['Full', 'Good', 'Moderate', 'Limited'];

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _submitting = true);
    // The BlocListener closes the sheet on success or surfaces an error;
    // we must NOT pop here as well or we'd pop the page underneath too
    // (the sheet uses the root navigator), causing a black screen.
    widget.bloc.add(SubmitProgressLog(
      painLevel: _painLevel,
      mobility: _mobility,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return BlocListener<UserProfileBloc, UserProfileState>(
      bloc: widget.bloc,
      listener: (_, state) {
        if (!mounted) return;
        if (state is ProgressLogSubmitted) {
          Navigator.of(context).pop();
        } else if (state is ProgressLogError) {
          setState(() => _submitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.logTodaysProgress,
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(primaryColor),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              t.painLevelValue('$_painLevel'),
              style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 14, color: Color(primaryColor)),
            ),
            Slider(
              value: _painLevel.toDouble(),
              min: 0,
              max: 10,
              divisions: 10,
              activeColor: const Color(primaryColor),
              label: '$_painLevel',
              onChanged: (v) => setState(() => _painLevel = v.round()),
            ),
            const SizedBox(height: 12),
            Text(
              t.mobility,
              style: const TextStyle(fontFamily: 'PoppinsRegular', fontSize: 14, color: Color(primaryColor)),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _mobility,
              hint: Text(t.selectMobility, style: const TextStyle(fontFamily: 'PoppinsRegular')),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              items: _mobilityOptions.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontFamily: 'PoppinsRegular')))).toList(),
              onChanged: (v) => setState(() => _mobility = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Notes (optional)',
                hintStyle: const TextStyle(fontFamily: 'PoppinsRegular', color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(primaryColor),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _submitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Submit', style: TextStyle(fontFamily: 'PoppinsRegular', fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
