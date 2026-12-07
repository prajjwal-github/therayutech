class PainLevelPoint {
  final String date;
  final double painLevel;

  PainLevelPoint({required this.date, required this.painLevel});

  factory PainLevelPoint.fromJson(Map<String, dynamic> json) {
    return PainLevelPoint(
      date: json['date'] ?? '—',
      painLevel: (json['painLevel'] as num?)?.toDouble() ?? 0,
    );
  }
}

class PhysiotherapyProgress {
  final double? painLevel;
  final String? mobility;
  final double? painReductionPercentage;

  final double? prevPainLevel;
  final String? prevMobility;
  final String? forwardBend;
  final String? prevForwardBend;
  final String? backwardBend;
  final String? prevBackwardBend;

  final String? progress;
  final String? functionalActivity;

  final String? lastWeekDateRange;
  final double? lastWeekPainLevel;
  final String? lastWeekMobility;
  final String? focus;
  final String? improvement;

  final List<PainLevelPoint> painLevelHistory;

  PhysiotherapyProgress({
    this.painLevel,
    this.mobility,
    this.painReductionPercentage,
    this.prevPainLevel,
    this.prevMobility,
    this.forwardBend,
    this.prevForwardBend,
    this.backwardBend,
    this.prevBackwardBend,
    this.progress,
    this.functionalActivity,
    this.lastWeekDateRange,
    this.lastWeekPainLevel,
    this.lastWeekMobility,
    this.focus,
    this.improvement,
    required this.painLevelHistory,
  });

  factory PhysiotherapyProgress.fromJson(Map<String, dynamic> json) {
    return PhysiotherapyProgress(
      painLevel: (json['painLevel'] as num?)?.toDouble(),
      mobility: json['mobility'],
      painReductionPercentage:
          (json['painReductionPercentage'] as num?)?.toDouble(),
      prevPainLevel: (json['prevPainLevel'] as num?)?.toDouble(),
      prevMobility: json['prevMobility'],
      forwardBend: json['forwardBend'],
      prevForwardBend: json['prevForwardBend'],
      backwardBend: json['backwardBend'],
      prevBackwardBend: json['prevBackwardBend'],
      progress: json['progress'],
      functionalActivity: json['functionalActivity'],
      lastWeekDateRange: json['lastWeekDateRange'],
      lastWeekPainLevel: (json['lastWeekPainLevel'] as num?)?.toDouble(),
      lastWeekMobility: json['lastWeekMobility'],
      focus: json['focus'],
      improvement: json['improvement'],
      painLevelHistory: (json['painLevelHistory'] as List? ?? [])
          .map((e) => PainLevelPoint.fromJson(e))
          .toList(),
    );
  }
}

class ProgressModel {
  final PhysiotherapyProgress? physiotherapy;

  ProgressModel({this.physiotherapy});

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      physiotherapy: json['physiotherapy'] != null
          ? PhysiotherapyProgress.fromJson(json['physiotherapy'])
          : null,
    );
  }
}
