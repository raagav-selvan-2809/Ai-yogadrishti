import 'dart:math' as math;

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import 'yoga_models.dart';

class ScoringEngine {
  static double calculateAngle(
    PoseLandmark first,
    PoseLandmark middle,
    PoseLandmark last,
  ) {
    final double radians =
        math.atan2(last.y - middle.y, last.x - middle.x) -
        math.atan2(first.y - middle.y, first.x - middle.x);
    double angle = (radians * 180 / math.pi).abs();
    if (angle > 180) {
      angle = 360 - angle;
    }
    return angle;
  }

  static ScoreReport evaluate({
    required AsanaProfile asana,
    required ParticipantLevel level,
    required Map<JudgingView, Pose> captures,
  }) {
    final List<CriterionResult> details = <CriterionResult>[];
    final Map<JudgingView, List<double>> perViewScores =
        <JudgingView, List<double>>{};
    double weightedEarned = 0;
    double weightedTotal = 0;
    int observedCriteria = 0;

    for (final PoseCriterion criterion in asana.criteria) {
      final List<_Observation> observations = <_Observation>[];
      final Iterable<JudgingView> candidateViews = captures.keys.where(
        (JudgingView view) => criterion.preferredViews.contains(view),
      );

      for (final JudgingView view in candidateViews) {
        final Pose pose = captures[view]!;
        final PoseLandmark? first = pose.landmarks[criterion.joints.first];
        final PoseLandmark? middle = pose.landmarks[criterion.joints.middle];
        final PoseLandmark? last = pose.landmarks[criterion.joints.last];

        if (!_isVisible(first) || !_isVisible(middle) || !_isVisible(last)) {
          continue;
        }

        final double actualAngle = calculateAngle(first!, middle!, last!);
        final double score = _scoreCriterion(
          actualAngle: actualAngle,
          criterion: criterion,
          level: level,
        );

        observations.add(
          _Observation(view: view, actualAngle: actualAngle, score: score),
        );
        perViewScores.putIfAbsent(view, () => <double>[]).add(score);
      }

      if (observations.isEmpty) {
        continue;
      }

      observedCriteria += 1;
      final double averageAngle =
          observations
              .map((_Observation obs) => obs.actualAngle)
              .reduce((double a, double b) => a + b) /
          observations.length;
      final double averageScore =
          observations
              .map((_Observation obs) => obs.score)
              .reduce((double a, double b) => a + b) /
          observations.length;

      weightedEarned += averageScore * criterion.weight;
      weightedTotal += 100 * criterion.weight;

      details.add(
        CriterionResult(
          label: criterion.label,
          targetAngle: _round1(criterion.idealAngle),
          actualAngle: _round1(averageAngle),
          score: _round1(averageScore),
          feedback: _feedbackForObservation(
            actualAngle: averageAngle,
            criterion: criterion,
            score: averageScore,
          ),
          coachingCue: criterion.coachingCue,
          observedViews: observations
              .map((_Observation obs) => obs.view.label)
              .toList(),
        ),
      );
    }

    final double techniqueScore = weightedTotal == 0
        ? 0
        : _round1((weightedEarned / weightedTotal) * 100);
    final double viewCoverage =
        (captures.length / JudgingView.values.length) * 100;
    final double criteriaCoverage = asana.criteria.isEmpty
        ? 0
        : (observedCriteria / asana.criteria.length) * 100;
    final double coverageScore = _round1(
      (viewCoverage * 0.6) + (criteriaCoverage * 0.4),
    );
    final double consistencyScore = _round1(
      _consistencyFrom(perViewScores, viewCoverage),
    );

    final double totalScore = _round1(
      (techniqueScore * 0.8) + (consistencyScore * 0.1) + (coverageScore * 0.1),
    );

    details.sort(
      (CriterionResult a, CriterionResult b) => b.score.compareTo(a.score),
    );
    final String bestArea = details.isEmpty ? '-' : details.first.label;
    final String improvementArea = details.isEmpty ? '-' : details.last.label;

    return ScoreReport(
      totalScore: totalScore,
      techniqueScore: techniqueScore,
      consistencyScore: consistencyScore,
      coverageScore: coverageScore,
      bestArea: bestArea,
      improvementArea: improvementArea,
      summary: _summaryFor(totalScore),
      details: details,
    );
  }

  static ScoreReport simulate({
    required AsanaProfile asana,
    required ParticipantLevel level,
  }) {
    final math.Random random = math.Random(
      asana.id.hashCode ^ level.name.hashCode ^ DateTime.now().millisecond,
    );
    final List<CriterionResult> details = <CriterionResult>[];
    double total = 0;

    for (final PoseCriterion criterion in asana.criteria) {
      final double bias = switch (level) {
        ParticipantLevel.beginner => 0.65,
        ParticipantLevel.intermediate => 0.85,
        ParticipantLevel.advanced => 1.0,
      };

      final double deviation =
          random.nextDouble() * criterion.tolerance * (1.6 - bias);
      final bool underTarget = random.nextBool();
      final double actualAngle = underTarget
          ? criterion.idealAngle - deviation
          : criterion.idealAngle + deviation;
      final double score = _scoreCriterion(
        actualAngle: actualAngle,
        criterion: criterion,
        level: level,
      );

      details.add(
        CriterionResult(
          label: criterion.label,
          targetAngle: _round1(criterion.idealAngle),
          actualAngle: _round1(actualAngle),
          score: _round1(score),
          feedback: _feedbackForObservation(
            actualAngle: actualAngle,
            criterion: criterion,
            score: score,
          ),
          coachingCue: criterion.coachingCue,
          observedViews: const <String>['Simulated demo'],
        ),
      );
      total += score;
    }

    details.sort(
      (CriterionResult a, CriterionResult b) => b.score.compareTo(a.score),
    );
    final double techniqueScore = details.isEmpty
        ? 0
        : _round1(total / details.length);
    final double consistencyScore = _round1(88 + random.nextDouble() * 8);
    final double coverageScore = 100;
    final double totalScore = _round1(
      (techniqueScore * 0.8) + (consistencyScore * 0.1) + (coverageScore * 0.1),
    );

    return ScoreReport(
      totalScore: totalScore,
      techniqueScore: techniqueScore,
      consistencyScore: consistencyScore,
      coverageScore: coverageScore,
      bestArea: details.isEmpty ? '-' : details.first.label,
      improvementArea: details.isEmpty ? '-' : details.last.label,
      summary: 'Simulation mode used. ${_summaryFor(totalScore)}',
      details: details,
    );
  }

  static bool _isVisible(PoseLandmark? landmark) {
    if (landmark == null) {
      return false;
    }
    return landmark.likelihood >= 0.35;
  }

  static double _scoreCriterion({
    required double actualAngle,
    required PoseCriterion criterion,
    required ParticipantLevel level,
  }) {
    final double allowed = criterion.tolerance * level.toleranceMultiplier;
    final double softBand = allowed * 0.45;
    final double diff = (criterion.idealAngle - actualAngle).abs();

    if (diff <= softBand) {
      return 100;
    }

    final double penaltySlope = criterion.critical ? 4.2 : 3.2;
    final double score = 100 - ((diff - softBand) * penaltySlope);
    return score.clamp(0, 100).toDouble();
  }

  static String _feedbackForObservation({
    required double actualAngle,
    required PoseCriterion criterion,
    required double score,
  }) {
    if (score >= 95) {
      return 'Competition-ready alignment.';
    }
    if (score >= 85) {
      return 'Minor refinement needed.';
    }

    final double delta = criterion.idealAngle - actualAngle;
    if (delta > 0) {
      return 'Open by ${delta.abs().round()}° for cleaner alignment.';
    }
    return 'Close by ${delta.abs().round()}° for cleaner alignment.';
  }

  static double _consistencyFrom(
    Map<JudgingView, List<double>> perViewScores,
    double viewCoverage,
  ) {
    if (perViewScores.isEmpty) {
      return 0;
    }

    final List<double> viewMeans = perViewScores.values
        .map(
          (List<double> values) =>
              values.reduce((double a, double b) => a + b) / values.length,
        )
        .toList();

    if (viewMeans.length == 1) {
      return math.min(75, 55 + (viewCoverage * 0.2));
    }

    final double spread =
        viewMeans.reduce(math.max) - viewMeans.reduce(math.min);
    final double base = (100 - (spread * 1.2)).clamp(0, 100).toDouble();
    return (base * 0.8) + (viewCoverage * 0.2);
  }

  static String _summaryFor(double totalScore) {
    if (totalScore >= 90) {
      return 'Elite competitive execution with strong alignment control.';
    }
    if (totalScore >= 80) {
      return 'Strong performance with small adjustments needed for a podium-ready finish.';
    }
    if (totalScore >= 65) {
      return 'Clear structure is present, but the protocol highlights visible corrections.';
    }
    return 'Foundational alignment needs improvement before competition-level judging.';
  }

  static double _round1(double value) {
    return double.parse(value.toStringAsFixed(1));
  }
}

class _Observation {
  const _Observation({
    required this.view,
    required this.actualAngle,
    required this.score,
  });

  final JudgingView view;
  final double actualAngle;
  final double score;
}
