import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'yoga_models.dart';

class YogadrishtiStore extends ChangeNotifier {
  List<CompetitionRecord> _competitions = <CompetitionRecord>[];
  bool _initialized = false;

  bool get initialized => _initialized;

  List<CompetitionRecord> get competitions =>
      List<CompetitionRecord>.unmodifiable(_competitions);

  int get competitionCount => _competitions.length;

  int get participantCount => _competitions.fold<int>(
    0,
    (int total, CompetitionRecord competition) =>
        total + competition.evaluations.length,
  );

  double get averageScore {
    final List<double> scores = _competitions
        .expand(
          (CompetitionRecord competition) => competition.evaluations.map(
            (ParticipantEvaluation entry) => entry.report.totalScore,
          ),
        )
        .toList();

    if (scores.isEmpty) {
      return 0;
    }

    final double total = scores.reduce((double a, double b) => a + b);
    return double.parse((total / scores.length).toStringAsFixed(1));
  }

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    if (kIsWeb) {
      _initialized = true;
      notifyListeners();
      return;
    }

    try {
      final File file = await _storageFile();
      if (await file.exists()) {
        final String raw = await file.readAsString();
        final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
        _competitions = decoded
            .map(
              (dynamic value) => CompetitionRecord.fromJson(
                Map<String, dynamic>.from(value as Map),
              ),
            )
            .toList();
      }
    } catch (_) {
      _competitions = <CompetitionRecord>[];
    }

    _initialized = true;
    notifyListeners();
  }

  CompetitionRecord? competitionById(String competitionId) {
    try {
      return _competitions.firstWhere(
        (CompetitionRecord competition) => competition.id == competitionId,
      );
    } catch (_) {
      return null;
    }
  }

  Future<CompetitionRecord> createCompetition({
    required String name,
    required String venue,
    required String division,
    required DateTime date,
    required String createdBy,
    String protocolName = 'Yogadrishti Multi-View Protocol v1',
  }) async {
    final CompetitionRecord competition = CompetitionRecord(
      id: _newId('cmp'),
      name: name,
      venue: venue,
      division: division,
      date: date,
      createdBy: createdBy,
      protocolName: protocolName,
      evaluations: const <ParticipantEvaluation>[],
    );

    _competitions = <CompetitionRecord>[competition, ..._competitions];
    await _persist();
    notifyListeners();
    return competition;
  }

  Future<void> saveEvaluation({
    required String competitionId,
    required ParticipantEvaluation evaluation,
  }) async {
    final Map<JudgingView, String> persistedPaths = await _persistImages(
      competitionId: competitionId,
      evaluationId: evaluation.id,
      imagePaths: evaluation.imagePaths,
    );

    _competitions = _competitions.map((CompetitionRecord competition) {
      if (competition.id != competitionId) {
        return competition;
      }

      final List<ParticipantEvaluation> updated = <ParticipantEvaluation>[
        evaluation.copyWith(imagePaths: persistedPaths),
        ...competition.evaluations,
      ];

      return competition.copyWith(evaluations: updated);
    }).toList();

    await _persist();
    notifyListeners();
  }

  Future<void> deleteCompetition(String competitionId) async {
    _competitions = _competitions
        .where(
          (CompetitionRecord competition) => competition.id != competitionId,
        )
        .toList();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteEvaluation({
    required String competitionId,
    required String evaluationId,
  }) async {
    _competitions = _competitions.map((CompetitionRecord competition) {
      if (competition.id != competitionId) {
        return competition;
      }

      final List<ParticipantEvaluation> updated = competition.evaluations
          .where(
            (ParticipantEvaluation evaluation) => evaluation.id != evaluationId,
          )
          .toList();

      return competition.copyWith(evaluations: updated);
    }).toList();

    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    if (kIsWeb) {
      return;
    }

    final File file = await _storageFile();
    final String payload = jsonEncode(
      _competitions
          .map((CompetitionRecord competition) => competition.toJson())
          .toList(),
    );
    await file.writeAsString(payload, flush: true);
  }

  Future<Map<JudgingView, String>> _persistImages({
    required String competitionId,
    required String evaluationId,
    required Map<JudgingView, String> imagePaths,
  }) async {
    if (kIsWeb || imagePaths.isEmpty) {
      return imagePaths;
    }

    try {
      final Directory documents = await getApplicationDocumentsDirectory();
      final Directory targetDir = Directory(
        '${documents.path}/yogadrishti_media/$competitionId/$evaluationId',
      );
      await targetDir.create(recursive: true);

      final Map<JudgingView, String> persisted = <JudgingView, String>{};
      for (final MapEntry<JudgingView, String> entry in imagePaths.entries) {
        final File source = File(entry.value);
        if (!await source.exists()) {
          continue;
        }

        final String extension = _fileExtension(entry.value);
        final String destinationPath =
            '${targetDir.path}/${entry.key.name}$extension';
        final File copied = await source.copy(destinationPath);
        persisted[entry.key] = copied.path;
      }
      return persisted;
    } catch (_) {
      return imagePaths;
    }
  }

  Future<File> _storageFile() async {
    final Directory documents = await getApplicationDocumentsDirectory();
    return File('${documents.path}/yogadrishti_store.json');
  }

  String _newId(String prefix) {
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}';
  }

  String _fileExtension(String path) {
    final int dot = path.lastIndexOf('.');
    if (dot == -1) {
      return '.jpg';
    }
    return path.substring(dot);
  }
}
