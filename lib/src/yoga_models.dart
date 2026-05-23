import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

enum ParticipantLevel { beginner, intermediate, advanced }

extension ParticipantLevelX on ParticipantLevel {
  String get label {
    switch (this) {
      case ParticipantLevel.beginner:
        return 'Beginner';
      case ParticipantLevel.intermediate:
        return 'Intermediate';
      case ParticipantLevel.advanced:
        return 'Advanced';
    }
  }

  double get toleranceMultiplier {
    switch (this) {
      case ParticipantLevel.beginner:
        return 1.2;
      case ParticipantLevel.intermediate:
        return 1.0;
      case ParticipantLevel.advanced:
        return 0.85;
    }
  }
}

enum AsanaCategory {
  standing,
  balance,
  forwardFold,
  seated,
  twist,
  backbend,
  armBalance,
  inversion,
}

extension AsanaCategoryX on AsanaCategory {
  String get label {
    switch (this) {
      case AsanaCategory.standing:
        return 'Standing';
      case AsanaCategory.balance:
        return 'Balance';
      case AsanaCategory.forwardFold:
        return 'Forward Fold';
      case AsanaCategory.seated:
        return 'Seated';
      case AsanaCategory.twist:
        return 'Twist';
      case AsanaCategory.backbend:
        return 'Backbend';
      case AsanaCategory.armBalance:
        return 'Arm Balance';
      case AsanaCategory.inversion:
        return 'Inversion';
    }
  }
}

enum JudgingView { front, rightProfile, rear, leftProfile }

extension JudgingViewX on JudgingView {
  String get label {
    switch (this) {
      case JudgingView.front:
        return 'Front';
      case JudgingView.rightProfile:
        return 'Right Profile';
      case JudgingView.rear:
        return 'Rear';
      case JudgingView.leftProfile:
        return 'Left Profile';
    }
  }

  String get shortLabel {
    switch (this) {
      case JudgingView.front:
        return '0°';
      case JudgingView.rightProfile:
        return '90°';
      case JudgingView.rear:
        return '180°';
      case JudgingView.leftProfile:
        return '270°';
    }
  }

  String get instruction {
    switch (this) {
      case JudgingView.front:
        return 'Face the camera with the full body visible.';
      case JudgingView.rightProfile:
        return 'Turn right so the pose profile is visible.';
      case JudgingView.rear:
        return 'Show the rear alignment and symmetry clearly.';
      case JudgingView.leftProfile:
        return 'Turn left for the opposite side profile.';
    }
  }
}

class JointTriplet {
  const JointTriplet(this.first, this.middle, this.last);

  final PoseLandmarkType first;
  final PoseLandmarkType middle;
  final PoseLandmarkType last;
}

class PoseCriterion {
  const PoseCriterion({
    required this.key,
    required this.label,
    required this.joints,
    required this.idealAngle,
    required this.tolerance,
    required this.weight,
    required this.coachingCue,
    required this.preferredViews,
    this.critical = false,
  });

  final String key;
  final String label;
  final JointTriplet joints;
  final double idealAngle;
  final double tolerance;
  final double weight;
  final String coachingCue;
  final Set<JudgingView> preferredViews;
  final bool critical;
}

class AsanaProfile {
  const AsanaProfile({
    required this.id,
    required this.name,
    required this.sanskritName,
    required this.category,
    required this.recommendedLevel,
    required this.protocolNote,
    required this.criteria,
  });

  final String id;
  final String name;
  final String sanskritName;
  final AsanaCategory category;
  final ParticipantLevel recommendedLevel;
  final String protocolNote;
  final List<PoseCriterion> criteria;
}

class CriterionResult {
  const CriterionResult({
    required this.label,
    required this.targetAngle,
    required this.actualAngle,
    required this.score,
    required this.feedback,
    required this.coachingCue,
    required this.observedViews,
  });

  final String label;
  final double targetAngle;
  final double actualAngle;
  final double score;
  final String feedback;
  final String coachingCue;
  final List<String> observedViews;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'label': label,
    'targetAngle': targetAngle,
    'actualAngle': actualAngle,
    'score': score,
    'feedback': feedback,
    'coachingCue': coachingCue,
    'observedViews': observedViews,
  };

  factory CriterionResult.fromJson(Map<String, dynamic> json) {
    return CriterionResult(
      label: json['label'] as String? ?? '',
      targetAngle: (json['targetAngle'] as num?)?.toDouble() ?? 0,
      actualAngle: (json['actualAngle'] as num?)?.toDouble() ?? 0,
      score: (json['score'] as num?)?.toDouble() ?? 0,
      feedback: json['feedback'] as String? ?? '',
      coachingCue: json['coachingCue'] as String? ?? '',
      observedViews: (json['observedViews'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic value) => value.toString())
          .toList(),
    );
  }
}

class ScoreReport {
  const ScoreReport({
    required this.totalScore,
    required this.techniqueScore,
    required this.consistencyScore,
    required this.coverageScore,
    required this.bestArea,
    required this.improvementArea,
    required this.summary,
    required this.details,
  });

  final double totalScore;
  final double techniqueScore;
  final double consistencyScore;
  final double coverageScore;
  final String bestArea;
  final String improvementArea;
  final String summary;
  final List<CriterionResult> details;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'totalScore': totalScore,
    'techniqueScore': techniqueScore,
    'consistencyScore': consistencyScore,
    'coverageScore': coverageScore,
    'bestArea': bestArea,
    'improvementArea': improvementArea,
    'summary': summary,
    'details': details
        .map((CriterionResult result) => result.toJson())
        .toList(),
  };

  factory ScoreReport.fromJson(Map<String, dynamic> json) {
    return ScoreReport(
      totalScore: (json['totalScore'] as num?)?.toDouble() ?? 0,
      techniqueScore: (json['techniqueScore'] as num?)?.toDouble() ?? 0,
      consistencyScore: (json['consistencyScore'] as num?)?.toDouble() ?? 0,
      coverageScore: (json['coverageScore'] as num?)?.toDouble() ?? 0,
      bestArea: json['bestArea'] as String? ?? '-',
      improvementArea: json['improvementArea'] as String? ?? '-',
      summary: json['summary'] as String? ?? '',
      details: (json['details'] as List<dynamic>? ?? <dynamic>[])
          .map(
            (dynamic value) => CriterionResult.fromJson(
              Map<String, dynamic>.from(value as Map),
            ),
          )
          .toList(),
    );
  }
}

class ParticipantProfile {
  const ParticipantProfile({
    required this.name,
    required this.entryNumber,
    required this.institution,
    required this.ageGroup,
    required this.level,
    required this.asanaId,
  });

  final String name;
  final String entryNumber;
  final String institution;
  final String ageGroup;
  final ParticipantLevel level;
  final String asanaId;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': name,
    'entryNumber': entryNumber,
    'institution': institution,
    'ageGroup': ageGroup,
    'level': level.name,
    'asanaId': asanaId,
  };

  factory ParticipantProfile.fromJson(Map<String, dynamic> json) {
    return ParticipantProfile(
      name: json['name'] as String? ?? '',
      entryNumber: json['entryNumber'] as String? ?? '',
      institution: json['institution'] as String? ?? '',
      ageGroup: json['ageGroup'] as String? ?? '',
      level: parseEnum(
        ParticipantLevel.values,
        json['level'] as String?,
        ParticipantLevel.beginner,
      ),
      asanaId: json['asanaId'] as String? ?? '',
    );
  }
}

class ParticipantEvaluation {
  const ParticipantEvaluation({
    required this.id,
    required this.competitionId,
    required this.participant,
    required this.asanaName,
    required this.report,
    required this.imagePaths,
    required this.evaluatedAt,
  });

  final String id;
  final String competitionId;
  final ParticipantProfile participant;
  final String asanaName;
  final ScoreReport report;
  final Map<JudgingView, String> imagePaths;
  final DateTime evaluatedAt;

  ParticipantEvaluation copyWith({Map<JudgingView, String>? imagePaths}) {
    return ParticipantEvaluation(
      id: id,
      competitionId: competitionId,
      participant: participant,
      asanaName: asanaName,
      report: report,
      imagePaths: imagePaths ?? this.imagePaths,
      evaluatedAt: evaluatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'competitionId': competitionId,
    'participant': participant.toJson(),
    'asanaName': asanaName,
    'report': report.toJson(),
    'imagePaths': imagePaths.map(
      (JudgingView key, String value) =>
          MapEntry<String, String>(key.name, value),
    ),
    'evaluatedAt': evaluatedAt.toIso8601String(),
  };

  factory ParticipantEvaluation.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> rawPaths = Map<String, dynamic>.from(
      json['imagePaths'] as Map? ?? <String, dynamic>{},
    );

    return ParticipantEvaluation(
      id: json['id'] as String? ?? '',
      competitionId: json['competitionId'] as String? ?? '',
      participant: ParticipantProfile.fromJson(
        Map<String, dynamic>.from(
          json['participant'] as Map? ?? <String, dynamic>{},
        ),
      ),
      asanaName: json['asanaName'] as String? ?? '',
      report: ScoreReport.fromJson(
        Map<String, dynamic>.from(
          json['report'] as Map? ?? <String, dynamic>{},
        ),
      ),
      imagePaths: rawPaths.map(
        (String key, dynamic value) => MapEntry<JudgingView, String>(
          parseEnum(JudgingView.values, key, JudgingView.front),
          value.toString(),
        ),
      ),
      evaluatedAt:
          DateTime.tryParse(json['evaluatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class CompetitionRecord {
  const CompetitionRecord({
    required this.id,
    required this.name,
    required this.venue,
    required this.division,
    required this.date,
    required this.createdBy,
    required this.protocolName,
    required this.evaluations,
  });

  final String id;
  final String name;
  final String venue;
  final String division;
  final DateTime date;
  final String createdBy;
  final String protocolName;
  final List<ParticipantEvaluation> evaluations;

  CompetitionRecord copyWith({List<ParticipantEvaluation>? evaluations}) {
    return CompetitionRecord(
      id: id,
      name: name,
      venue: venue,
      division: division,
      date: date,
      createdBy: createdBy,
      protocolName: protocolName,
      evaluations: evaluations ?? this.evaluations,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'venue': venue,
    'division': division,
    'date': date.toIso8601String(),
    'createdBy': createdBy,
    'protocolName': protocolName,
    'evaluations': evaluations
        .map((ParticipantEvaluation evaluation) => evaluation.toJson())
        .toList(),
  };

  factory CompetitionRecord.fromJson(Map<String, dynamic> json) {
    return CompetitionRecord(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      venue: json['venue'] as String? ?? '',
      division: json['division'] as String? ?? '',
      date:
          DateTime.tryParse(json['date'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      createdBy: json['createdBy'] as String? ?? '',
      protocolName: json['protocolName'] as String? ?? '',
      evaluations: (json['evaluations'] as List<dynamic>? ?? <dynamic>[])
          .map(
            (dynamic value) => ParticipantEvaluation.fromJson(
              Map<String, dynamic>.from(value as Map),
            ),
          )
          .toList(),
    );
  }
}

T parseEnum<T extends Enum>(Iterable<T> values, String? rawValue, T fallback) {
  if (rawValue == null) {
    return fallback;
  }

  for (final T value in values) {
    if (value.name == rawValue) {
      return value;
    }
  }

  return fallback;
}
