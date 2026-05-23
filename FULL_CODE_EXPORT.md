# YOGADRISHTI Full Code Export

## pubspec.yaml
```yaml
name: yogadrishti_app
description: "Yogadrishti is an AI-assisted yoga competition judging system."
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ^3.10.3

dependencies:
  flutter:
    sdk: flutter
  camera: ^0.11.3
  cupertino_icons: ^1.0.8
  google_mlkit_pose_detection: ^0.14.0
  path_provider: ^2.1.5

dev_dependencies:
  flutter_lints: ^6.0.0
  flutter_test:
    sdk: flutter

flutter:
  uses-material-design: true

```

## lib/main.dart
```dart
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import 'src/asana_catalog.dart';
import 'src/scoring_engine.dart';
import 'src/yoga_models.dart';
import 'src/yogadrishti_store.dart';

const String kCreatorCredit = 'RAAGAV SELVAN A G';
const Color kDeepInk = Color(0xFF0F2D33);
const Color kOcean = Color(0xFF0E8C84);
const Color kSand = Color(0xFFF6EFE4);
const Color kLeaf = Color(0xFFDCEEE7);
const Color kSun = Color(0xFFE19C37);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final YogadrishtiStore store = YogadrishtiStore();
  await store.initialize();

  List<CameraDescription> cameras = <CameraDescription>[];
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    try {
      cameras = await availableCameras();
    } catch (_) {
      cameras = <CameraDescription>[];
    }
  }

  runApp(YogadrishtiApp(store: store, cameras: cameras));
}

class YogadrishtiApp extends StatelessWidget {
  const YogadrishtiApp({super.key, required this.store, required this.cameras});

  final YogadrishtiStore store;
  final List<CameraDescription> cameras;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: kOcean,
      primary: kOcean,
      secondary: kSun,
      surface: Colors.white,
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'YOGADRISHTI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: kSand,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: kDeepInk,
        ),
        cardTheme: CardThemeData(
          color: Colors.white.withValues(alpha: 0.94),
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.92),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kOcean, width: 1.4),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: kLeaf,
          selectedColor: kOcean.withValues(alpha: 0.16),
          labelStyle: const TextStyle(
            color: kDeepInk,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: BorderSide.none,
          ),
        ),
      ),
      home: DashboardScreen(store: store, cameras: cameras),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.cameras,
  });

  final YogadrishtiStore store;
  final List<CameraDescription> cameras;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, _) {
        return Scaffold(
          body: YogadrishtiBackdrop(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'YOGADRISHTI',
                              style: Theme.of(context).textTheme.displaySmall
                                  ?.copyWith(
                                    color: kDeepInk,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1.6,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'AI-powered yoga competition judging with multi-view capture, joint-angle scoring, and transparent rankings.',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: const Color(0xFF35545A)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AsanaLibraryScreen(store: store),
                            ),
                          );
                        },
                        icon: const Icon(Icons.menu_book_outlined),
                        label: const Text('Library'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  HeroPanel(
                    onStart: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CompetitionSetupScreen(
                            store: store,
                            cameras: cameras,
                          ),
                        ),
                      );
                    },
                    onArchive: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ArchiveScreen(store: store, cameras: cameras),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: StatCard(
                          title: 'Competitions',
                          value: '${store.competitionCount}',
                          caption: 'saved events',
                          accent: kOcean,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Participants',
                          value: '${store.participantCount}',
                          caption: 'judged entries',
                          accent: kSun,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Average',
                          value: store.averageScore == 0
                              ? '-'
                              : store.averageScore.toStringAsFixed(1),
                          caption: 'score / 100',
                          accent: kDeepInk,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const SectionCard(
                    title: 'Competition Protocol',
                    subtitle:
                        'This build is designed for objective yoga judging rather than casual pose feedback.',
                    child: Column(
                      children: <Widget>[
                        ProtocolRow(
                          icon: Icons.flip_camera_android_outlined,
                          text:
                              'Front, right profile, rear, and left profile views are used for capture.',
                        ),
                        SizedBox(height: 12),
                        ProtocolRow(
                          icon: Icons.straighten_outlined,
                          text:
                              'Each asana is scored by weighted joint-angle checkpoints.',
                        ),
                        SizedBox(height: 12),
                        ProtocolRow(
                          icon: Icons.analytics_outlined,
                          text:
                              'The report shows technique, consistency, coverage, best area, and improvement area.',
                        ),
                        SizedBox(height: 12),
                        ProtocolRow(
                          icon: Icons.verified_outlined,
                          text:
                              'Creator credit is embedded as RAAGAV SELVAN A G.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionCard(
                    title: 'Recent Competitions',
                    subtitle: store.competitions.isEmpty
                        ? 'No competitions have been created yet.'
                        : 'Open the latest event console and continue judging.',
                    child: store.competitions.isEmpty
                        ? EmptyCard(
                            title: 'Start your first competition',
                            body:
                                'Create an event, register competitors, and capture each pose through the multi-view judging flow.',
                            actionLabel: 'New competition',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => CompetitionSetupScreen(
                                    store: store,
                                    cameras: cameras,
                                  ),
                                ),
                              );
                            },
                          )
                        : Column(
                            children: store.competitions.take(5).map((
                              CompetitionRecord competition,
                            ) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: CompetitionTile(
                                  competition: competition,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            CompetitionConsoleScreen(
                                              store: store,
                                              cameras: cameras,
                                              competitionId: competition.id,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class CompetitionSetupScreen extends StatefulWidget {
  const CompetitionSetupScreen({
    super.key,
    required this.store,
    required this.cameras,
  });

  final YogadrishtiStore store;
  final List<CameraDescription> cameras;

  @override
  State<CompetitionSetupScreen> createState() => _CompetitionSetupScreenState();
}

class _CompetitionSetupScreenState extends State<CompetitionSetupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _venue = TextEditingController();
  final TextEditingController _division = TextEditingController(
    text: 'Open Division',
  );
  DateTime _date = DateTime.now();
  bool _creating = false;

  @override
  void dispose() {
    _name.dispose();
    _venue.dispose();
    _division.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (value != null) {
      setState(() {
        _date = value;
      });
    }
  }

  Future<void> _createCompetition() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _creating = true;
    });

    final CompetitionRecord competition = await widget.store.createCompetition(
      name: _name.text.trim(),
      venue: _venue.text.trim(),
      division: _division.text.trim(),
      date: _date,
      createdBy: kCreatorCredit,
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CompetitionConsoleScreen(
          store: widget.store,
          cameras: widget.cameras,
          competitionId: competition.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BrandedAppBar(
        title: 'New Competition',
        subtitle: 'Create the judging console',
      ),
      body: YogadrishtiBackdrop(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: <Widget>[
              SectionCard(
                title: 'Event Setup',
                subtitle:
                    'Build a clean competition shell before adding participants.',
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: <Widget>[
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Competition name',
                          prefixIcon: Icon(Icons.emoji_events_outlined),
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _venue,
                        decoration: const InputDecoration(
                          labelText: 'Venue / institution',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _division,
                        decoration: const InputDecoration(
                          labelText: 'Division / category',
                          prefixIcon: Icon(Icons.layers_outlined),
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Competition date',
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  formatDate(_date),
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                              const Icon(Icons.edit_calendar_outlined),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _creating ? null : _createCompetition,
                          icon: _creating
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.arrow_forward),
                          label: Text(
                            _creating ? 'Creating...' : 'Create Competition',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CompetitionConsoleScreen extends StatelessWidget {
  const CompetitionConsoleScreen({
    super.key,
    required this.store,
    required this.cameras,
    required this.competitionId,
  });

  final YogadrishtiStore store;
  final List<CameraDescription> cameras;
  final String competitionId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, _) {
        final CompetitionRecord? competition = store.competitionById(
          competitionId,
        );

        if (competition == null) {
          return Scaffold(
            appBar: const BrandedAppBar(title: 'Competition'),
            body: const Center(child: Text('Competition not found.')),
          );
        }

        final List<ParticipantEvaluation> rankings =
            List<ParticipantEvaluation>.from(competition.evaluations)..sort(
              (ParticipantEvaluation a, ParticipantEvaluation b) =>
                  b.report.totalScore.compareTo(a.report.totalScore),
            );

        return Scaffold(
          appBar: BrandedAppBar(
            title: competition.name,
            subtitle: competition.division,
            actions: <Widget>[
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AsanaLibraryScreen(store: store),
                    ),
                  );
                },
                icon: const Icon(Icons.menu_book_outlined),
              ),
            ],
          ),
          body: YogadrishtiBackdrop(
            child: SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: <Widget>[
                  SectionCard(
                    title: 'Competition Console',
                    subtitle: competition.protocolName,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: <Widget>[
                            InfoChip(
                              icon: Icons.location_on_outlined,
                              label: competition.venue,
                            ),
                            InfoChip(
                              icon: Icons.calendar_today_outlined,
                              label: formatDate(competition.date),
                            ),
                            const InfoChip(
                              icon: Icons.verified_outlined,
                              label: kCreatorCredit,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: StatCard(
                                title: 'Entries',
                                value: '${rankings.length}',
                                caption: 'saved evaluations',
                                accent: kOcean,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatCard(
                                title: 'Best',
                                value: rankings.isEmpty
                                    ? '-'
                                    : rankings.first.report.totalScore
                                          .toStringAsFixed(1),
                                caption: 'highest score',
                                accent: kSun,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ParticipantRegistrationScreen(
                                    store: store,
                                    cameras: cameras,
                                    competitionId: competition.id,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.person_add_alt_1),
                            label: const Text('Register Participant'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionCard(
                    title: 'Leaderboard Snapshot',
                    subtitle: rankings.isEmpty
                        ? 'No participant has been judged yet.'
                        : 'Current competition ranking.',
                    child: rankings.isEmpty
                        ? EmptyCard(
                            title: 'No scores yet',
                            body:
                                'Add a participant and run the judging flow to generate rankings.',
                            actionLabel: 'Add participant',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ParticipantRegistrationScreen(
                                    store: store,
                                    cameras: cameras,
                                    competitionId: competition.id,
                                  ),
                                ),
                              );
                            },
                          )
                        : Column(
                            children: rankings
                                .take(5)
                                .toList()
                                .asMap()
                                .entries
                                .map((
                                  MapEntry<int, ParticipantEvaluation> entry,
                                ) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: RankingTile(
                                      rank: entry.key + 1,
                                      evaluation: entry.value,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                EvaluationDetailScreen(
                                                  evaluation: entry.value,
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                })
                                .toList(),
                          ),
                  ),
                  if (rankings.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LeaderboardScreen(competition: competition),
                            ),
                          );
                        },
                        icon: const Icon(Icons.leaderboard_outlined),
                        label: const Text('Open full leaderboard'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class ParticipantRegistrationScreen extends StatefulWidget {
  const ParticipantRegistrationScreen({
    super.key,
    required this.store,
    required this.cameras,
    required this.competitionId,
  });

  final YogadrishtiStore store;
  final List<CameraDescription> cameras;
  final String competitionId;

  @override
  State<ParticipantRegistrationScreen> createState() =>
      _ParticipantRegistrationScreenState();
}

class _ParticipantRegistrationScreenState
    extends State<ParticipantRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _entry = TextEditingController();
  final TextEditingController _institution = TextEditingController();

  ParticipantLevel _level = ParticipantLevel.beginner;
  String _ageGroup = 'Under 14';
  String _asanaId = AsanaCatalog.all.first.id;

  @override
  void dispose() {
    _name.dispose();
    _entry.dispose();
    _institution.dispose();
    super.dispose();
  }

  void _startJudging() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final ParticipantProfile participant = ParticipantProfile(
      name: _name.text.trim(),
      entryNumber: _entry.text.trim(),
      institution: _institution.text.trim(),
      ageGroup: _ageGroup,
      level: _level,
      asanaId: _asanaId,
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CaptureScreen(
          store: widget.store,
          cameras: widget.cameras,
          competitionId: widget.competitionId,
          participant: participant,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsanaProfile asana = AsanaCatalog.byId(_asanaId);

    return Scaffold(
      appBar: const BrandedAppBar(
        title: 'Register Participant',
        subtitle: 'Prepare the judging session',
      ),
      body: YogadrishtiBackdrop(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: <Widget>[
              SectionCard(
                title: 'Competitor Profile',
                subtitle:
                    'Enter the candidate information and choose the competition asana.',
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: <Widget>[
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Participant name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _entry,
                        decoration: const InputDecoration(
                          labelText: 'Entry number',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _institution,
                        decoration: const InputDecoration(
                          labelText: 'School / academy',
                          prefixIcon: Icon(Icons.school_outlined),
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _ageGroup,
                        decoration: const InputDecoration(
                          labelText: 'Age group',
                          prefixIcon: Icon(Icons.groups_2_outlined),
                        ),
                        items:
                            const <String>[
                              'Under 10',
                              'Under 14',
                              'Under 18',
                              'Open',
                              'Professional',
                            ].map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() {
                              _ageGroup = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<ParticipantLevel>(
                        initialValue: _level,
                        decoration: const InputDecoration(
                          labelText: 'Level',
                          prefixIcon: Icon(Icons.flag_outlined),
                        ),
                        items: ParticipantLevel.values.map((
                          ParticipantLevel value,
                        ) {
                          return DropdownMenuItem<ParticipantLevel>(
                            value: value,
                            child: Text(value.label),
                          );
                        }).toList(),
                        onChanged: (ParticipantLevel? value) {
                          if (value != null) {
                            setState(() {
                              _level = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _asanaId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Asana',
                          prefixIcon: Icon(Icons.self_improvement_outlined),
                        ),
                        items: AsanaCatalog.all.map((AsanaProfile value) {
                          return DropdownMenuItem<String>(
                            value: value.id,
                            child: Text(
                              '${value.name} • ${value.sanskritName}',
                            ),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() {
                              _asanaId = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _startJudging,
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: const Text('Start Judging'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: asana.name,
                subtitle: asana.sanskritName,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        InfoChip(
                          icon: Icons.category_outlined,
                          label: asana.category.label,
                        ),
                        InfoChip(
                          icon: Icons.analytics_outlined,
                          label: '${asana.criteria.length} checkpoints',
                        ),
                        InfoChip(
                          icon: Icons.flag_outlined,
                          label: 'Recommended ${asana.recommendedLevel.label}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      asana.protocolNote,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({
    super.key,
    required this.store,
    required this.cameras,
    required this.competitionId,
    required this.participant,
  });

  final YogadrishtiStore store;
  final List<CameraDescription> cameras;
  final String competitionId;
  final ParticipantProfile participant;

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  late final AsanaProfile _asana = AsanaCatalog.byId(
    widget.participant.asanaId,
  );
  late final PoseDetector _streamDetector = PoseDetector(
    options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
  );
  late final PoseDetector _stillDetector = PoseDetector(
    options: PoseDetectorOptions(
      mode: PoseDetectionMode.single,
      model: PoseDetectionModel.accurate,
    ),
  );

  CameraController? _controller;
  final Map<JudgingView, String> _images = <JudgingView, String>{};
  final Map<JudgingView, Pose> _poses = <JudgingView, Pose>{};

  int _currentIndex = 0;
  bool _processing = false;
  bool _capturing = false;
  Pose? _livePose;
  String _message = 'Prepare the camera.';
  String? _cameraError;

  JudgingView get _currentView => JudgingView.values[_currentIndex];

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (widget.cameras.isEmpty) {
      setState(() {
        _cameraError =
            'No supported mobile camera is available here. You can still run demo scoring.';
      });
      return;
    }

    try {
      final CameraDescription camera = widget.cameras.firstWhere(
        (CameraDescription value) =>
            value.lensDirection == CameraLensDirection.back,
        orElse: () => widget.cameras.first,
      );

      final CameraController controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await controller.initialize();
      await controller.startImageStream(_processCameraImage);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _message = _currentView.instruction;
      });
    } catch (_) {
      setState(() {
        _cameraError =
            'Camera initialization failed. Run the demo mode here or use an Android/iOS device.';
      });
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_processing || _capturing) {
      return;
    }

    final InputImage? inputImage = _inputImageFromCameraImage(image);
    if (inputImage == null) {
      return;
    }

    _processing = true;
    try {
      final List<Pose> poses = await _streamDetector.processImage(inputImage);
      if (!mounted) {
        return;
      }

      if (poses.isEmpty) {
        setState(() {
          _livePose = null;
          _message = 'No pose detected. ${_currentView.instruction}';
        });
        return;
      }

      final Pose pose = poses.first;
      setState(() {
        _livePose = pose;
        _message = _liveGuidance(pose);
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = _currentView.instruction;
        });
      }
    } finally {
      _processing = false;
    }
  }

  String _liveGuidance(Pose pose) {
    for (final PoseCriterion criterion in _asana.criteria) {
      if (!criterion.preferredViews.contains(_currentView)) {
        continue;
      }

      final PoseLandmark? first = pose.landmarks[criterion.joints.first];
      final PoseLandmark? middle = pose.landmarks[criterion.joints.middle];
      final PoseLandmark? last = pose.landmarks[criterion.joints.last];
      if (first == null || middle == null || last == null) {
        continue;
      }

      final double angle = ScoringEngine.calculateAngle(first, middle, last);
      return '${criterion.label}: ${angle.toStringAsFixed(0)}° / target ${criterion.idealAngle.toStringAsFixed(0)}°';
    }

    return _currentView.instruction;
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final CameraController? controller = _controller;
    if (controller == null) {
      return null;
    }

    final InputImageFormat? format = InputImageFormatValue.fromRawValue(
      image.format.raw,
    );
    if (format == null) {
      return null;
    }

    final WriteBuffer bytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      bytes.putUint8List(plane.bytes);
    }

    final InputImageRotation rotation =
        InputImageRotationValue.fromRawValue(
          controller.description.sensorOrientation,
        ) ??
        InputImageRotation.rotation0deg;

    return InputImage.fromBytes(
      bytes: bytes.done().buffer.asUint8List(),
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Future<void> _capture() async {
    final CameraController? controller = _controller;
    if (controller == null || _capturing) {
      _openDemo();
      return;
    }

    setState(() {
      _capturing = true;
    });

    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }

      final XFile shot = await controller.takePicture();
      final List<Pose> poses = await _stillDetector.processImage(
        InputImage.fromFilePath(shot.path),
      );

      if (!mounted) {
        return;
      }

      if (poses.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pose was not clear. Please recapture this view.'),
          ),
        );
        await controller.startImageStream(_processCameraImage);
        setState(() {
          _capturing = false;
        });
        return;
      }

      _images[_currentView] = shot.path;
      _poses[_currentView] = poses.first;

      if (_currentIndex == JudgingView.values.length - 1) {
        final ScoreReport report = ScoringEngine.evaluate(
          asana: _asana,
          level: widget.participant.level,
          captures: _poses,
        );

        if (!mounted) {
          return;
        }

        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ResultScreen(
              store: widget.store,
              cameras: widget.cameras,
              competitionId: widget.competitionId,
              participant: widget.participant,
              asana: _asana,
              imagePaths: _images,
              report: report,
              simulationMode: false,
            ),
          ),
        );
        return;
      }

      setState(() {
        _currentIndex += 1;
        _capturing = false;
        _livePose = null;
        _message = JudgingView.values[_currentIndex].instruction;
      });

      await controller.startImageStream(_processCameraImage);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Capture failed. Try again.')),
        );
        setState(() {
          _capturing = false;
        });
      }
    }
  }

  void _openDemo() {
    final ScoreReport report = ScoringEngine.simulate(
      asana: _asana,
      level: widget.participant.level,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          store: widget.store,
          cameras: widget.cameras,
          competitionId: widget.competitionId,
          participant: widget.participant,
          asana: _asana,
          imagePaths: const <JudgingView, String>{},
          report: report,
          simulationMode: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _streamDetector.close();
    _stillDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CameraController? controller = _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: BrandedAppBar(
        title: widget.participant.name,
        subtitle: '${_asana.name} • ${_currentView.label}',
        foregroundColor: Colors.white,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (controller != null && controller.value.isInitialized)
            CameraPreview(controller)
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF08191D), Color(0xFF12353C)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          if (_livePose != null &&
              controller != null &&
              controller.value.previewSize != null)
            CustomPaint(
              painter: PosePainter(
                pose: _livePose!,
                absoluteImageSize: controller.value.previewSize!,
              ),
            ),
          Positioned(
            top: 24,
            left: 18,
            right: 18,
            child: Column(
              children: <Widget>[
                CaptureProgress(currentIndex: _currentIndex),
                const SizedBox(height: 12),
                CaptureInfoCard(
                  asanaName: _asana.name,
                  view: _currentView,
                  message: _message,
                ),
              ],
            ),
          ),
          if (_cameraError != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Camera unavailable',
                          style: TextStyle(
                            color: kDeepInk,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(_cameraError!),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _openDemo,
                            icon: const Icon(Icons.auto_awesome_outlined),
                            label: const Text('Run demo scoring'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 28,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white38),
                      backgroundColor: Colors.black.withValues(alpha: 0.26),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                    onPressed: _openDemo,
                    icon: const Icon(Icons.bolt_outlined),
                    label: const Text('Demo'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: kSun,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                    onPressed: _capturing ? null : _capture,
                    icon: _capturing
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.camera_alt_outlined),
                    label: Text(
                      _capturing
                          ? 'Capturing...'
                          : 'Capture ${_currentView.shortLabel}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.store,
    required this.cameras,
    required this.competitionId,
    required this.participant,
    required this.asana,
    required this.imagePaths,
    required this.report,
    required this.simulationMode,
  });

  final YogadrishtiStore store;
  final List<CameraDescription> cameras;
  final String competitionId;
  final ParticipantProfile participant;
  final AsanaProfile asana;
  final Map<JudgingView, String> imagePaths;
  final ScoreReport report;
  final bool simulationMode;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _saving = false;

  Future<void> _save() async {
    setState(() {
      _saving = true;
    });

    final ParticipantEvaluation evaluation = ParticipantEvaluation(
      id: 'eval-${DateTime.now().microsecondsSinceEpoch}',
      competitionId: widget.competitionId,
      participant: widget.participant,
      asanaName: widget.asana.name,
      report: widget.report,
      imagePaths: widget.imagePaths,
      evaluatedAt: DateTime.now(),
    );

    await widget.store.saveEvaluation(
      competitionId: widget.competitionId,
      evaluation: evaluation,
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => CompetitionConsoleScreen(
          store: widget.store,
          cameras: widget.cameras,
          competitionId: widget.competitionId,
        ),
      ),
      (Route<dynamic> route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = scoreColor(widget.report.totalScore);

    return Scaffold(
      appBar: const BrandedAppBar(
        title: 'Judging Result',
        subtitle: 'Competition score report',
      ),
      body: YogadrishtiBackdrop(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: <Widget>[
              SectionCard(
                title: widget.participant.name,
                subtitle:
                    '${widget.asana.name} • ${widget.participant.entryNumber}',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (widget.simulationMode)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: kSun.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text(
                          'Demo scoring was used because live capture was unavailable in this environment.',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    if (widget.simulationMode) const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            accent.withValues(alpha: 0.96),
                            kDeepInk,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        children: <Widget>[
                          Text(
                            widget.report.totalScore.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 58,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -2,
                            ),
                          ),
                          const Text(
                            'Final Score / 100',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: <Widget>[
                              ScorePill(
                                label: 'Technique',
                                value: widget.report.techniqueScore,
                              ),
                              ScorePill(
                                label: 'Consistency',
                                value: widget.report.consistencyScore,
                              ),
                              ScorePill(
                                label: 'Coverage',
                                value: widget.report.coverageScore,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.report.summary,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: HighlightBox(
                            title: 'Best area',
                            value: widget.report.bestArea,
                            icon: Icons.star_outline,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: HighlightBox(
                            title: 'Improve',
                            value: widget.report.improvementArea,
                            icon: Icons.build_outlined,
                            color: Colors.deepOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Checkpoint Report',
                subtitle:
                    'Each measurement is scored against the selected asana protocol.',
                child: Column(
                  children: widget.report.details.map((CriterionResult result) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: MetricTile(result: result),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              if (widget.imagePaths.isNotEmpty)
                SectionCard(
                  title: 'Captured Views',
                  subtitle: 'Saved reference captures for this evaluation.',
                  child: SizedBox(
                    height: 150,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: widget.imagePaths.entries.map((
                        MapEntry<JudgingView, String> entry,
                      ) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: ImageCard(
                            label: entry.key.label,
                            path: entry.value,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              if (widget.imagePaths.isNotEmpty) const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.arrow_back_outlined),
                      label: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_saving ? 'Saving...' : 'Save & Return'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key, required this.competition});

  final CompetitionRecord competition;

  @override
  Widget build(BuildContext context) {
    final List<ParticipantEvaluation> rankings =
        List<ParticipantEvaluation>.from(competition.evaluations)..sort(
          (ParticipantEvaluation a, ParticipantEvaluation b) =>
              b.report.totalScore.compareTo(a.report.totalScore),
        );

    return Scaffold(
      appBar: BrandedAppBar(title: competition.name, subtitle: 'Leaderboard'),
      body: YogadrishtiBackdrop(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: rankings.asMap().entries.map((
              MapEntry<int, ParticipantEvaluation> entry,
            ) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RankingTile(
                  rank: entry.key + 1,
                  evaluation: entry.value,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            EvaluationDetailScreen(evaluation: entry.value),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key, required this.store, required this.cameras});

  final YogadrishtiStore store;
  final List<CameraDescription> cameras;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, _) {
        return Scaffold(
          appBar: const BrandedAppBar(
            title: 'Competition Archive',
            subtitle: 'Saved events and evaluations',
          ),
          body: YogadrishtiBackdrop(
            child: SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: <Widget>[
                  if (store.competitions.isEmpty)
                    const SectionCard(
                      title: 'Archive Empty',
                      subtitle: 'No competition has been saved yet.',
                      child: Text(
                        'Completed events will appear here automatically.',
                      ),
                    )
                  else
                    ...store.competitions.map((CompetitionRecord competition) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CompetitionTile(
                          competition: competition,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CompetitionConsoleScreen(
                                  store: store,
                                  cameras: cameras,
                                  competitionId: competition.id,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AsanaLibraryScreen extends StatefulWidget {
  const AsanaLibraryScreen({super.key, required this.store});

  final YogadrishtiStore store;

  @override
  State<AsanaLibraryScreen> createState() => _AsanaLibraryScreenState();
}

class _AsanaLibraryScreenState extends State<AsanaLibraryScreen> {
  String _query = '';
  AsanaCategory? _category;

  @override
  Widget build(BuildContext context) {
    final List<AsanaProfile> filtered = AsanaCatalog.all.where((
      AsanaProfile item,
    ) {
      final bool categoryMatch =
          _category == null || item.category == _category;
      final bool queryMatch =
          _query.isEmpty ||
          item.name.toLowerCase().contains(_query.toLowerCase()) ||
          item.sanskritName.toLowerCase().contains(_query.toLowerCase());
      return categoryMatch && queryMatch;
    }).toList();

    return Scaffold(
      appBar: const BrandedAppBar(
        title: 'Asana Library',
        subtitle: 'Competition-ready pose catalog',
      ),
      body: YogadrishtiBackdrop(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: <Widget>[
              SectionCard(
                title: 'Browse',
                subtitle:
                    'The catalog includes standing, balance, seated, twist, backbend, arm balance, and inversion asanas.',
                child: Column(
                  children: <Widget>[
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search asana name',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (String value) {
                        setState(() {
                          _query = value;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        FilterChip(
                          selected: _category == null,
                          label: const Text('All'),
                          onSelected: (_) {
                            setState(() {
                              _category = null;
                            });
                          },
                        ),
                        ...AsanaCategory.values.map((AsanaCategory category) {
                          return FilterChip(
                            selected: category == _category,
                            label: Text(category.label),
                            onSelected: (_) {
                              setState(() {
                                _category = category;
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Asanas',
                subtitle: '${filtered.length} poses match your filter.',
                child: Column(
                  children: filtered.map((AsanaProfile asana) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => _showAsanaSheet(context, asana),
                        child: Ink(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: kLeaf,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(
                                  Icons.self_improvement_outlined,
                                  color: kOcean,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      asana.name,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(asana.sanskritName),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: <Widget>[
                                        Chip(label: Text(asana.category.label)),
                                        Chip(
                                          label: Text(
                                            '${asana.criteria.length} checkpoints',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAsanaSheet(BuildContext context, AsanaProfile asana) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    asana.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: kDeepInk,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(asana.sanskritName),
                  const SizedBox(height: 14),
                  Text(asana.protocolNote),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      InfoChip(
                        icon: Icons.category_outlined,
                        label: asana.category.label,
                      ),
                      InfoChip(
                        icon: Icons.flag_outlined,
                        label: asana.recommendedLevel.label,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ...asana.criteria.map((PoseCriterion criterion) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CriterionCard(criterion: criterion),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class EvaluationDetailScreen extends StatelessWidget {
  const EvaluationDetailScreen({super.key, required this.evaluation});

  final ParticipantEvaluation evaluation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BrandedAppBar(
        title: evaluation.participant.name,
        subtitle: '${evaluation.asanaName} • ${evaluation.report.totalScore}',
      ),
      body: YogadrishtiBackdrop(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: <Widget>[
              SectionCard(
                title: 'Summary',
                subtitle:
                    '${evaluation.participant.institution} • ${evaluation.participant.ageGroup}',
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: StatCard(
                            title: 'Final',
                            value: evaluation.report.totalScore.toStringAsFixed(
                              1,
                            ),
                            caption: 'score / 100',
                            accent: scoreColor(evaluation.report.totalScore),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Technique',
                            value: evaluation.report.techniqueScore
                                .toStringAsFixed(1),
                            caption: 'weighted',
                            accent: kOcean,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      evaluation.report.summary,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Metrics',
                subtitle: 'Saved scoring details for this evaluation.',
                child: Column(
                  children: evaluation.report.details.map((
                    CriterionResult result,
                  ) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: MetricTile(result: result),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class YogadrishtiBackdrop extends StatelessWidget {
  const YogadrishtiBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            Color(0xFFF8F1E7),
            Color(0xFFE6F3EE),
            Color(0xFFF6EEDF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -80,
            right: -30,
            child: GlowOrb(color: kSun.withValues(alpha: 0.16), size: 220),
          ),
          Positioned(
            top: 210,
            left: -60,
            child: GlowOrb(color: kOcean.withValues(alpha: 0.12), size: 170),
          ),
          Positioned(
            bottom: -50,
            right: 16,
            child: GlowOrb(color: kDeepInk.withValues(alpha: 0.06), size: 180),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class BrandedAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandedAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.foregroundColor = kDeepInk,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Color foregroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      foregroundColor: foregroundColor,
      titleSpacing: 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: TextStyle(
                color: foregroundColor.withValues(alpha: 0.72),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
      actions: actions,
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: kDeepInk,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF58757A)),
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class HeroPanel extends StatelessWidget {
  const HeroPanel({super.key, required this.onStart, required this.onArchive});

  final VoidCallback onStart;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[kDeepInk, kOcean],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Created by RAAGAV SELVAN A G',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Transform yoga judging from subjectivity to measurable protocol.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1.08,
              letterSpacing: -1.1,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Multi-view capture, weighted angle scoring, transparent reporting, and competition-ready archive flow.',
            style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: kSun,
                  foregroundColor: Colors.white,
                ),
                onPressed: onStart,
                icon: const Icon(Icons.play_circle_outline),
                label: const Text('Start competition'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                ),
                onPressed: onArchive,
                icon: const Icon(Icons.history_outlined),
                label: const Text('Open archive'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.caption,
    required this.accent,
  });

  final String title;
  final String value;
  final String caption;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.insights_outlined, color: accent),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: kDeepInk,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: Theme.of(context).textTheme.bodyLarge),
          Text(caption, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class ProtocolRow extends StatelessWidget {
  const ProtocolRow({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: kLeaf,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: kOcean, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    );
  }
}

class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: kLeaf,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: kOcean),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class CompetitionTile extends StatelessWidget {
  const CompetitionTile({
    super.key,
    required this.competition,
    required this.onTap,
  });

  final CompetitionRecord competition;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double best = competition.evaluations.isEmpty
        ? 0
        : competition.evaluations
              .map((ParticipantEvaluation value) => value.report.totalScore)
              .reduce((double a, double b) => a > b ? a : b);

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: kOcean.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.emoji_events_outlined, color: kOcean),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    competition.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${competition.division} • ${competition.venue}'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      Chip(label: Text(formatDate(competition.date))),
                      Chip(
                        label: Text(
                          '${competition.evaluations.length} entries',
                        ),
                      ),
                      if (best > 0)
                        Chip(label: Text('Best ${best.toStringAsFixed(1)}')),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class EmptyCard extends StatelessWidget {
  const EmptyCard({
    super.key,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onPressed,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kLeaf.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(body),
          const SizedBox(height: 14),
          FilledButton(onPressed: onPressed, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class RankingTile extends StatelessWidget {
  const RankingTile({
    super.key,
    required this.rank,
    required this.evaluation,
    required this.onTap,
  });

  final int rank;
  final ParticipantEvaluation evaluation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color accent = scoreColor(evaluation.report.totalScore);

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.center,
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    evaluation.participant.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${evaluation.asanaName} • ${evaluation.participant.institution}',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    evaluation.report.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              evaluation.report.totalScore.toStringAsFixed(1),
              style: TextStyle(
                color: accent,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScorePill extends StatelessWidget {
  const ScorePill({super.key, required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        '$label ${value.toStringAsFixed(1)}',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class HighlightBox extends StatelessWidget {
  const HighlightBox({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({super.key, required this.result});

  final CriterionResult result;

  @override
  Widget build(BuildContext context) {
    final Color accent = scoreColor(result.score);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  result.label,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                result.score.toStringAsFixed(1),
                style: TextStyle(
                  color: accent,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(result.feedback),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              Chip(
                label: Text('Target ${result.targetAngle.toStringAsFixed(0)}°'),
              ),
              Chip(
                label: Text('Actual ${result.actualAngle.toStringAsFixed(0)}°'),
              ),
              ...result.observedViews.map(
                (String value) => Chip(label: Text(value)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            result.coachingCue,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class CriterionCard extends StatelessWidget {
  const CriterionCard({super.key, required this.criterion});

  final PoseCriterion criterion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kLeaf.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            criterion.label,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(criterion.coachingCue),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              Chip(
                label: Text(
                  'Ideal ${criterion.idealAngle.toStringAsFixed(0)}°',
                ),
              ),
              Chip(
                label: Text(
                  'Tolerance ${criterion.tolerance.toStringAsFixed(0)}°',
                ),
              ),
              Chip(
                label: Text(
                  criterion.preferredViews
                      .map((JudgingView view) => view.shortLabel)
                      .join(', '),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CaptureProgress extends StatelessWidget {
  const CaptureProgress({super.key, required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: JudgingView.values.asMap().entries.map((
          MapEntry<int, JudgingView> entry,
        ) {
          final bool active = entry.key == currentIndex;
          final bool done = entry.key < currentIndex;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: done
                      ? kOcean
                      : active
                      ? kSun
                      : Colors.white12,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  entry.value.shortLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CaptureInfoCard extends StatelessWidget {
  const CaptureInfoCard({
    super.key,
    required this.asanaName,
    required this.view,
    required this.message,
  });

  final String asanaName;
  final JudgingView view;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(viewIcon(view), color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$asanaName • ${view.label}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  view.instruction,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: const TextStyle(
                    color: Colors.tealAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ImageCard extends StatelessWidget {
  const ImageCard({super.key, required this.label, required this.path});

  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    final File file = File(path);
    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (file.existsSync())
              Image.file(file, fit: BoxFit.cover)
            else
              Container(
                color: kLeaf,
                alignment: Alignment.center,
                child: const Icon(Icons.image_not_supported_outlined),
              ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                color: Colors.black54,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GlowOrb extends StatelessWidget {
  const GlowOrb({super.key, required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class PosePainter extends CustomPainter {
  PosePainter({required this.pose, required this.absoluteImageSize});

  final Pose pose;
  final Size absoluteImageSize;

  static const List<List<PoseLandmarkType>> _lines = <List<PoseLandmarkType>>[
    <PoseLandmarkType>[
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.rightShoulder,
    ],
    <PoseLandmarkType>[
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.leftElbow,
    ],
    <PoseLandmarkType>[PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist],
    <PoseLandmarkType>[
      PoseLandmarkType.rightShoulder,
      PoseLandmarkType.rightElbow,
    ],
    <PoseLandmarkType>[
      PoseLandmarkType.rightElbow,
      PoseLandmarkType.rightWrist,
    ],
    <PoseLandmarkType>[PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip],
    <PoseLandmarkType>[
      PoseLandmarkType.rightShoulder,
      PoseLandmarkType.rightHip,
    ],
    <PoseLandmarkType>[PoseLandmarkType.leftHip, PoseLandmarkType.rightHip],
    <PoseLandmarkType>[PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee],
    <PoseLandmarkType>[PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle],
    <PoseLandmarkType>[PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee],
    <PoseLandmarkType>[PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.tealAccent;
    final Paint pointPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = kSun;

    final double scaleX = size.width / absoluteImageSize.height;
    final double scaleY = size.height / absoluteImageSize.width;

    Offset mapPoint(PoseLandmark landmark) {
      return Offset(landmark.x * scaleX, landmark.y * scaleY);
    }

    for (final List<PoseLandmarkType> line in _lines) {
      final PoseLandmark? first = pose.landmarks[line[0]];
      final PoseLandmark? second = pose.landmarks[line[1]];
      if (first == null || second == null) {
        continue;
      }
      canvas.drawLine(mapPoint(first), mapPoint(second), linePaint);
    }

    for (final PoseLandmark landmark in pose.landmarks.values) {
      if (landmark.likelihood < 0.3) {
        continue;
      }
      canvas.drawCircle(mapPoint(landmark), 4.4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) {
    return oldDelegate.pose != pose ||
        oldDelegate.absoluteImageSize != absoluteImageSize;
  }
}

IconData viewIcon(JudgingView view) {
  switch (view) {
    case JudgingView.front:
      return Icons.front_hand_outlined;
    case JudgingView.rightProfile:
      return Icons.turn_right_outlined;
    case JudgingView.rear:
      return Icons.accessibility_new_outlined;
    case JudgingView.leftProfile:
      return Icons.turn_left_outlined;
  }
}

Color scoreColor(double score) {
  if (score >= 90) {
    return Colors.green.shade700;
  }
  if (score >= 75) {
    return kOcean;
  }
  if (score >= 60) {
    return kSun;
  }
  return Colors.red.shade700;
}

String formatDate(DateTime value) {
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${value.day} ${months[value.month - 1]} ${value.year}';
}

String? requiredField(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Required';
  }
  return null;
}

```

## lib/src/yoga_models.dart
```dart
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

```

## lib/src/asana_catalog.dart
```dart
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import 'yoga_models.dart';

const Set<JudgingView> sideViews = <JudgingView>{
  JudgingView.rightProfile,
  JudgingView.leftProfile,
};

const Set<JudgingView> frontRearViews = <JudgingView>{
  JudgingView.front,
  JudgingView.rear,
};

const Set<JudgingView> allViews = <JudgingView>{
  JudgingView.front,
  JudgingView.rightProfile,
  JudgingView.rear,
  JudgingView.leftProfile,
};

PoseCriterion metric({
  required String key,
  required String label,
  required JointTriplet joints,
  required double idealAngle,
  required double tolerance,
  required double weight,
  required String cue,
  required Set<JudgingView> views,
  bool critical = false,
}) {
  return PoseCriterion(
    key: key,
    label: label,
    joints: joints,
    idealAngle: idealAngle,
    tolerance: tolerance,
    weight: weight,
    coachingCue: cue,
    preferredViews: views,
    critical: critical,
  );
}

class AsanaCatalog {
  static final List<AsanaProfile> all = <AsanaProfile>[
    AsanaProfile(
      id: 'tadasana',
      name: 'Mountain Pose',
      sanskritName: 'Tadasana',
      category: AsanaCategory.standing,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'Use as the neutral baseline. Judges check vertical stacking, knee lock, and calm symmetry.',
      criteria: <PoseCriterion>[
        metric(
          key: 'spine_stack',
          label: 'Spine Stack',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.4,
          cue: 'Keep the shoulder, hip, and ankle in one vertical line.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'knee_extension',
          label: 'Knee Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 8,
          weight: 1.3,
          cue: 'Straighten both knees without gripping the quadriceps.',
          views: sideViews,
          critical: true,
        ),
      ],
    ),
    AsanaProfile(
      id: 'vrikshasana',
      name: 'Tree Pose',
      sanskritName: 'Vrikshasana',
      category: AsanaCategory.balance,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'Protocol prioritises standing-leg integrity, lifted chest, and hand symmetry.',
      criteria: <PoseCriterion>[
        metric(
          key: 'standing_leg',
          label: 'Standing Leg',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.5,
          cue: 'Lock the standing leg and root down through the ankle.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'bent_knee',
          label: 'Bent Knee Opening',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftKnee,
            PoseLandmarkType.leftAnkle,
          ),
          idealAngle: 55,
          tolerance: 14,
          weight: 1.1,
          cue: 'Open the lifted knee without collapsing the standing hip.',
          views: sideViews,
        ),
        metric(
          key: 'torso_vertical',
          label: 'Torso Vertical',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 12,
          weight: 1.2,
          cue: 'Lengthen upward instead of leaning into the standing leg.',
          views: sideViews,
        ),
        metric(
          key: 'arm_lift',
          label: 'Arm Lift',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 175,
          tolerance: 18,
          weight: 0.9,
          cue: 'Reach the arms upward evenly with soft shoulders.',
          views: frontRearViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'utkatasana',
      name: 'Chair Pose',
      sanskritName: 'Utkatasana',
      category: AsanaCategory.standing,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'Knee flexion, hip hinge, and arm extension decide the score in competition format.',
      criteria: <PoseCriterion>[
        metric(
          key: 'knee_bend',
          label: 'Knee Bend',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 95,
          tolerance: 12,
          weight: 1.4,
          cue:
              'Sink the hips while keeping the knees controlled over the feet.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'torso_lean',
          label: 'Torso Lean',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 118,
          tolerance: 14,
          weight: 1.1,
          cue: 'Create a long diagonal spine without rounding the chest.',
          views: sideViews,
        ),
        metric(
          key: 'arm_extension',
          label: 'Arm Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 175,
          tolerance: 16,
          weight: 0.9,
          cue: 'Reach both arms fully while keeping ribs contained.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'virabhadrasana_i',
      name: 'Warrior I',
      sanskritName: 'Virabhadrasana I',
      category: AsanaCategory.standing,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Front knee depth, rear leg extension, and overhead line are key scoring pillars.',
      criteria: <PoseCriterion>[
        metric(
          key: 'front_knee',
          label: 'Front Knee',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 90,
          tolerance: 12,
          weight: 1.4,
          cue: 'Stack the knee over the ankle with stable depth.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'rear_leg',
          label: 'Rear Leg',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftKnee,
            PoseLandmarkType.leftAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.3,
          cue:
              'Press strongly through the rear heel and straighten the back leg.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'arm_line',
          label: 'Arms Overhead',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 176,
          tolerance: 18,
          weight: 1.0,
          cue: 'Lift the arms straight up without flaring the ribs.',
          views: sideViews,
        ),
        metric(
          key: 'torso_upright',
          label: 'Torso Upright',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 168,
          tolerance: 14,
          weight: 1.0,
          cue: 'Stay vertical through the trunk instead of tipping forward.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'virabhadrasana_ii',
      name: 'Warrior II',
      sanskritName: 'Virabhadrasana II',
      category: AsanaCategory.standing,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Warrior II is judged on front knee depth, rear leg lock, and horizontal arm precision.',
      criteria: <PoseCriterion>[
        metric(
          key: 'front_knee',
          label: 'Front Knee',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 90,
          tolerance: 12,
          weight: 1.4,
          cue:
              'Maintain knee depth without letting the front knee drift inward.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'rear_leg',
          label: 'Rear Leg',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftKnee,
            PoseLandmarkType.leftAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.3,
          cue: 'Anchor the rear leg long and firm.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'arm_span',
          label: 'Arm Span',
          joints: const JointTriplet(
            PoseLandmarkType.leftWrist,
            PoseLandmarkType.leftShoulder,
            PoseLandmarkType.rightShoulder,
          ),
          idealAngle: 180,
          tolerance: 14,
          weight: 1.1,
          cue: 'Stretch both arms actively into one horizontal line.',
          views: frontRearViews,
        ),
        metric(
          key: 'torso_vertical',
          label: 'Torso Vertical',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 12,
          weight: 0.9,
          cue: 'Stack the torso directly above the pelvis.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'virabhadrasana_iii',
      name: 'Warrior III',
      sanskritName: 'Virabhadrasana III',
      category: AsanaCategory.balance,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'Competition scoring looks for one uninterrupted line from fingertips to lifted heel.',
      criteria: <PoseCriterion>[
        metric(
          key: 'body_line',
          label: 'Body Line',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.5,
          cue: 'Form a strong line through torso and standing leg.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'standing_leg',
          label: 'Standing Leg',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 8,
          weight: 1.4,
          cue: 'Keep the standing knee long and stable.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'lifted_leg',
          label: 'Lifted Leg',
          joints: const JointTriplet(
            PoseLandmarkType.leftShoulder,
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftAnkle,
          ),
          idealAngle: 175,
          tolerance: 16,
          weight: 1.1,
          cue: 'Lift the rear leg high without opening the hip.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'trikonasana',
      name: 'Triangle Pose',
      sanskritName: 'Trikonasana',
      category: AsanaCategory.standing,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Judges favour long leg lines, side-body length, and vertical arm stacking.',
      criteria: <PoseCriterion>[
        metric(
          key: 'front_leg',
          label: 'Front Leg',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 8,
          weight: 1.3,
          cue: 'Keep the front leg straight and active.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'side_bend',
          label: 'Side Bend',
          joints: const JointTriplet(
            PoseLandmarkType.leftShoulder,
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftKnee,
          ),
          idealAngle: 135,
          tolerance: 16,
          weight: 1.2,
          cue: 'Lengthen out first, then hinge into the side body.',
          views: sideViews,
        ),
        metric(
          key: 'upper_arm_stack',
          label: 'Upper Arm Stack',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftShoulder,
            PoseLandmarkType.leftWrist,
          ),
          idealAngle: 180,
          tolerance: 18,
          weight: 0.9,
          cue: 'Stack the top shoulder directly over the bottom shoulder.',
          views: frontRearViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'parsvakonasana',
      name: 'Extended Side Angle',
      sanskritName: 'Utthita Parsvakonasana',
      category: AsanaCategory.standing,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Look for deep lunge geometry, long side body, and continuous top-arm reach.',
      criteria: <PoseCriterion>[
        metric(
          key: 'front_knee',
          label: 'Front Knee',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 90,
          tolerance: 12,
          weight: 1.4,
          cue: 'Hold the front knee deep and stable.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'rear_leg',
          label: 'Rear Leg',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftKnee,
            PoseLandmarkType.leftAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.2,
          cue: 'Drive into the outer edge of the back foot.',
          views: sideViews,
        ),
        metric(
          key: 'side_line',
          label: 'Side Body Line',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 180,
          tolerance: 18,
          weight: 1.0,
          cue: 'Create one long diagonal from outer heel to fingertips.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'ardha_chandrasana',
      name: 'Half Moon Pose',
      sanskritName: 'Ardha Chandrasana',
      category: AsanaCategory.balance,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'Balance protocol checks standing-leg control, lifted-leg height, and open chest alignment.',
      criteria: <PoseCriterion>[
        metric(
          key: 'standing_leg',
          label: 'Standing Leg',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.4,
          cue: 'Keep the standing leg long and stable.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'lifted_leg',
          label: 'Lifted Leg Height',
          joints: const JointTriplet(
            PoseLandmarkType.leftShoulder,
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftAnkle,
          ),
          idealAngle: 180,
          tolerance: 16,
          weight: 1.1,
          cue: 'Lift the upper leg in line with the pelvis.',
          views: sideViews,
        ),
        metric(
          key: 'chest_open',
          label: 'Chest Opening',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftShoulder,
            PoseLandmarkType.leftWrist,
          ),
          idealAngle: 170,
          tolerance: 18,
          weight: 0.9,
          cue: 'Rotate the chest open while keeping balance.',
          views: frontRearViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'garudasana',
      name: 'Eagle Pose',
      sanskritName: 'Garudasana',
      category: AsanaCategory.balance,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Judges assess compactness, knee bend depth, and elbow lift without losing vertical balance.',
      criteria: <PoseCriterion>[
        metric(
          key: 'standing_bend',
          label: 'Standing Knee Bend',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 105,
          tolerance: 14,
          weight: 1.2,
          cue: 'Sink the hips without leaning forward too much.',
          views: sideViews,
        ),
        metric(
          key: 'torso_vertical',
          label: 'Torso Vertical',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 175,
          tolerance: 12,
          weight: 1.2,
          cue: 'Stay upright even in the wrapped bind.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'elbow_lift',
          label: 'Elbow Lift',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftShoulder,
            PoseLandmarkType.leftElbow,
          ),
          idealAngle: 90,
          tolerance: 18,
          weight: 0.9,
          cue:
              'Lift the elbows to shoulder height while softening the shoulders.',
          views: frontRearViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'natarajasana',
      name: 'Dancer Pose',
      sanskritName: 'Natarajasana',
      category: AsanaCategory.balance,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'A competition-grade dancer pose needs a strong base, open chest, and lifted rear leg.',
      criteria: <PoseCriterion>[
        metric(
          key: 'standing_leg',
          label: 'Standing Leg',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.4,
          cue: 'Keep the standing leg firm and vertical.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'rear_lift',
          label: 'Rear Leg Lift',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftKnee,
            PoseLandmarkType.leftAnkle,
          ),
          idealAngle: 85,
          tolerance: 16,
          weight: 1.1,
          cue: 'Kick strongly into the hand to lift the rear thigh.',
          views: sideViews,
        ),
        metric(
          key: 'chest_open',
          label: 'Chest Opening',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 150,
          tolerance: 20,
          weight: 1.0,
          cue: 'Open the chest forward without collapsing the lumbar spine.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'uttanasana',
      name: 'Standing Forward Fold',
      sanskritName: 'Uttanasana',
      category: AsanaCategory.forwardFold,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'Judges check whether the fold comes from the hips while the legs remain active.',
      criteria: <PoseCriterion>[
        metric(
          key: 'leg_extension',
          label: 'Leg Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.3,
          cue: 'Keep the knees long while lifting the kneecaps.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'hip_fold',
          label: 'Hip Fold',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 45,
          tolerance: 18,
          weight: 1.2,
          cue:
              'Hinge deeply from the hips rather than rounding only the spine.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'prasarita_padottanasana',
      name: 'Wide-Leg Forward Fold',
      sanskritName: 'Prasarita Padottanasana',
      category: AsanaCategory.forwardFold,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Wide base stability, straight knees, and clean hip flexion are the core judging checks.',
      criteria: <PoseCriterion>[
        metric(
          key: 'leg_extension',
          label: 'Straight Knees',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 8,
          weight: 1.3,
          cue: 'Lengthen both legs strongly into the floor.',
          views: sideViews,
        ),
        metric(
          key: 'wide_fold',
          label: 'Fold Depth',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 55,
          tolerance: 18,
          weight: 1.1,
          cue:
              'Fold from the crease of the hips instead of dropping the chest.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'paschimottanasana',
      name: 'Seated Forward Bend',
      sanskritName: 'Paschimottanasana',
      category: AsanaCategory.seated,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'Score seated folds by leg extension, spinal length, and depth without knee softening.',
      criteria: <PoseCriterion>[
        metric(
          key: 'leg_extension',
          label: 'Leg Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.2,
          cue: 'Press the thighs down and keep the knees long.',
          views: sideViews,
        ),
        metric(
          key: 'torso_fold',
          label: 'Torso Fold',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 50,
          tolerance: 16,
          weight: 1.2,
          cue: 'Lead the fold with the heart and keep the spine long.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'janu_sirsasana',
      name: 'Head-to-Knee Pose',
      sanskritName: 'Janu Sirsasana',
      category: AsanaCategory.seated,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'The protocol checks the extended leg, the folded knee, and the length of the reach.',
      criteria: <PoseCriterion>[
        metric(
          key: 'extended_leg',
          label: 'Extended Leg',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.2,
          cue: 'Keep the extended leg energized and straight.',
          views: sideViews,
        ),
        metric(
          key: 'folded_knee',
          label: 'Folded Knee',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftKnee,
            PoseLandmarkType.leftAnkle,
          ),
          idealAngle: 55,
          tolerance: 16,
          weight: 0.9,
          cue: 'Open the bent knee without collapsing the pelvis.',
          views: frontRearViews,
        ),
        metric(
          key: 'forward_reach',
          label: 'Forward Reach',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 55,
          tolerance: 18,
          weight: 1.1,
          cue: 'Rotate the chest toward the extended leg and lengthen forward.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'baddha_konasana',
      name: 'Bound Angle Pose',
      sanskritName: 'Baddha Konasana',
      category: AsanaCategory.seated,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'For seated hip openers, judges look at spinal height and symmetric knee release.',
      criteria: <PoseCriterion>[
        metric(
          key: 'spine_height',
          label: 'Spine Height',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 175,
          tolerance: 14,
          weight: 1.1,
          cue: 'Sit tall before deepening the hip opening.',
          views: sideViews,
        ),
        metric(
          key: 'knee_release',
          label: 'Knee Release',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftKnee,
            PoseLandmarkType.leftAnkle,
          ),
          idealAngle: 60,
          tolerance: 18,
          weight: 1.0,
          cue: 'Allow both knees to release evenly toward the floor.',
          views: frontRearViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'padmasana',
      name: 'Lotus Pose',
      sanskritName: 'Padmasana',
      category: AsanaCategory.seated,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Lotus is judged by spinal dignity, knee safety, and calm symmetry.',
      criteria: <PoseCriterion>[
        metric(
          key: 'spine_tall',
          label: 'Spine Tall',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 178,
          tolerance: 12,
          weight: 1.3,
          cue: 'Lift through the crown while relaxing the shoulders.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'knee_fold',
          label: 'Knee Fold',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 45,
          tolerance: 15,
          weight: 1.0,
          cue: 'Maintain the fold without forcing the knees.',
          views: frontRearViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'navasana',
      name: 'Boat Pose',
      sanskritName: 'Navasana',
      category: AsanaCategory.balance,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Boat pose scoring uses leg height, chest lift, and balance control.',
      criteria: <PoseCriterion>[
        metric(
          key: 'leg_lift',
          label: 'Leg Lift',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 165,
          tolerance: 16,
          weight: 1.2,
          cue: 'Lift through the inner legs and keep the knees long.',
          views: sideViews,
        ),
        metric(
          key: 'v_shape',
          label: 'Core V-Shape',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 80,
          tolerance: 14,
          weight: 1.3,
          cue: 'Balance on the sit bones with the chest lifted.',
          views: sideViews,
          critical: true,
        ),
      ],
    ),
    AsanaProfile(
      id: 'ardha_matsyendrasana',
      name: 'Half Lord of the Fishes',
      sanskritName: 'Ardha Matsyendrasana',
      category: AsanaCategory.twist,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Twisting protocol emphasises a tall axis before rotation and a grounded seat.',
      criteria: <PoseCriterion>[
        metric(
          key: 'spinal_lift',
          label: 'Spinal Lift',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 175,
          tolerance: 14,
          weight: 1.2,
          cue: 'Lift upward before adding the twist.',
          views: sideViews,
        ),
        metric(
          key: 'twist_openness',
          label: 'Twist Openness',
          joints: const JointTriplet(
            PoseLandmarkType.leftHip,
            PoseLandmarkType.leftShoulder,
            PoseLandmarkType.rightShoulder,
          ),
          idealAngle: 110,
          tolerance: 20,
          weight: 1.0,
          cue:
              'Rotate from the thoracic spine instead of pulling with the arms.',
          views: frontRearViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'phalakasana',
      name: 'Plank Pose',
      sanskritName: 'Phalakasana',
      category: AsanaCategory.armBalance,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'A strong plank is a straight-body test with stacked shoulders and active heels.',
      criteria: <PoseCriterion>[
        metric(
          key: 'body_line',
          label: 'Body Line',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 8,
          weight: 1.5,
          cue: 'Form one long line from shoulders to heels.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'arm_stack',
          label: 'Arm Stack',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightElbow,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.1,
          cue: 'Keep the arms straight with weight centered over the hands.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'chaturanga_dandasana',
      name: 'Four-Limbed Staff',
      sanskritName: 'Chaturanga Dandasana',
      category: AsanaCategory.armBalance,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'Chaturanga needs the body line to remain flat while elbows hold near ninety degrees.',
      criteria: <PoseCriterion>[
        metric(
          key: 'body_line',
          label: 'Body Line',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.4,
          cue: 'Do not drop the hips or pike upward.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'elbow_angle',
          label: 'Elbow Angle',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightElbow,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 90,
          tolerance: 14,
          weight: 1.2,
          cue: 'Pause with elbows near ninety degrees and forearms vertical.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'vasisthasana',
      name: 'Side Plank',
      sanskritName: 'Vasisthasana',
      category: AsanaCategory.armBalance,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'This pose is judged on stacked joints and a single diagonal line through the body.',
      criteria: <PoseCriterion>[
        metric(
          key: 'body_diagonal',
          label: 'Body Diagonal',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 12,
          weight: 1.4,
          cue: 'Lift the hips to maintain one strong line.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'support_arm',
          label: 'Support Arm',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightElbow,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.1,
          cue: 'Press the floor away and stack the shoulder over the wrist.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'bakasana',
      name: 'Crow Pose',
      sanskritName: 'Bakasana',
      category: AsanaCategory.armBalance,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'Arm balance judges look for compact lift, elbow control, and a forward gaze line.',
      criteria: <PoseCriterion>[
        metric(
          key: 'elbow_bend',
          label: 'Elbow Bend',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightElbow,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 110,
          tolerance: 18,
          weight: 1.1,
          cue: 'Bend the elbows enough to shelf the knees without collapsing.',
          views: sideViews,
        ),
        metric(
          key: 'hip_compactness',
          label: 'Hip Compactness',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 60,
          tolerance: 18,
          weight: 1.2,
          cue: 'Lift the hips high to keep the center of mass over the hands.',
          views: sideViews,
          critical: true,
        ),
      ],
    ),
    AsanaProfile(
      id: 'bhujangasana',
      name: 'Cobra Pose',
      sanskritName: 'Bhujangasana',
      category: AsanaCategory.backbend,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'Cobra is scored by spinal curve, shoulder opening, and elbow quality.',
      criteria: <PoseCriterion>[
        metric(
          key: 'back_curve',
          label: 'Back Curve',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 130,
          tolerance: 16,
          weight: 1.3,
          cue: 'Lengthen the front body while opening the chest forward.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'elbow_softness',
          label: 'Elbow Softness',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightElbow,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 145,
          tolerance: 18,
          weight: 0.9,
          cue: 'Keep the elbows slightly soft instead of locking out.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'salabhasana',
      name: 'Locust Pose',
      sanskritName: 'Salabhasana',
      category: AsanaCategory.backbend,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Locust is judged by chest lift, leg lift, and body length rather than compression.',
      criteria: <PoseCriterion>[
        metric(
          key: 'chest_lift',
          label: 'Chest Lift',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 155,
          tolerance: 18,
          weight: 1.1,
          cue: 'Lift the chest forward and up without crunching the neck.',
          views: sideViews,
        ),
        metric(
          key: 'leg_lift',
          label: 'Leg Lift',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 160,
          tolerance: 18,
          weight: 1.1,
          cue: 'Reach the legs long and high from the glutes.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'dhanurasana',
      name: 'Bow Pose',
      sanskritName: 'Dhanurasana',
      category: AsanaCategory.backbend,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'Bow pose protocol checks the chest lift, knee bend, and lifted thigh line.',
      criteria: <PoseCriterion>[
        metric(
          key: 'knee_bend',
          label: 'Knee Bend',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 70,
          tolerance: 16,
          weight: 1.1,
          cue: 'Kick the feet strongly into the hands to deepen the bend.',
          views: sideViews,
        ),
        metric(
          key: 'chest_lift',
          label: 'Chest Lift',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 165,
          tolerance: 18,
          weight: 1.2,
          cue: 'Lift the sternum forward as the thighs rise.',
          views: sideViews,
          critical: true,
        ),
      ],
    ),
    AsanaProfile(
      id: 'ustrasana',
      name: 'Camel Pose',
      sanskritName: 'Ustrasana',
      category: AsanaCategory.backbend,
      recommendedLevel: ParticipantLevel.intermediate,
      protocolNote:
          'Judging rewards hip extension, vertical thigh line, and open chest presentation.',
      criteria: <PoseCriterion>[
        metric(
          key: 'hip_extension',
          label: 'Hip Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 145,
          tolerance: 18,
          weight: 1.3,
          cue: 'Push the hips forward before dropping back.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'thigh_vertical',
          label: 'Thigh Vertical',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 90,
          tolerance: 16,
          weight: 1.0,
          cue: 'Keep the thighs roughly vertical instead of leaning backward.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'setu_bandhasana',
      name: 'Bridge Pose',
      sanskritName: 'Setu Bandhasana',
      category: AsanaCategory.backbend,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'Bridge is scored through hip height, knee alignment, and shoulder grounding.',
      criteria: <PoseCriterion>[
        metric(
          key: 'hip_lift',
          label: 'Hip Lift',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 150,
          tolerance: 18,
          weight: 1.2,
          cue: 'Lift the pelvis while keeping weight even through the feet.',
          views: sideViews,
        ),
        metric(
          key: 'knee_track',
          label: 'Knee Track',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 100,
          tolerance: 14,
          weight: 1.0,
          cue: 'Keep the knees stacked and parallel.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'urdhva_dhanurasana',
      name: 'Wheel Pose',
      sanskritName: 'Urdhva Dhanurasana',
      category: AsanaCategory.backbend,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'Wheel judging focuses on shoulder opening, arm drive, and strong hip lift.',
      criteria: <PoseCriterion>[
        metric(
          key: 'arm_drive',
          label: 'Arm Drive',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightElbow,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 165,
          tolerance: 16,
          weight: 1.1,
          cue: 'Press evenly through the hands to open the shoulders.',
          views: sideViews,
        ),
        metric(
          key: 'hip_height',
          label: 'Hip Height',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 145,
          tolerance: 18,
          weight: 1.2,
          cue: 'Lift the pelvis up and forward between the shoulders.',
          views: sideViews,
          critical: true,
        ),
      ],
    ),
    AsanaProfile(
      id: 'adho_mukha_svanasana',
      name: 'Downward Facing Dog',
      sanskritName: 'Adho Mukha Svanasana',
      category: AsanaCategory.inversion,
      recommendedLevel: ParticipantLevel.beginner,
      protocolNote:
          'The inverted V shape, straight arms, and straight legs define the score here.',
      criteria: <PoseCriterion>[
        metric(
          key: 'hip_angle',
          label: 'Hip V-Shape',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 82,
          tolerance: 14,
          weight: 1.3,
          cue: 'Lift the hips high to create a clear inverted V.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'arm_extension',
          label: 'Arm Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightElbow,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.0,
          cue: 'Press the hands away and keep the elbows long.',
          views: sideViews,
        ),
        metric(
          key: 'leg_extension',
          label: 'Leg Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.0,
          cue: 'Lengthen the back of the legs evenly.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'sarvangasana',
      name: 'Shoulder Stand',
      sanskritName: 'Sarvangasana',
      category: AsanaCategory.inversion,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'Shoulder stand is scored on vertical lift, hip stacking, and calm body line.',
      criteria: <PoseCriterion>[
        metric(
          key: 'vertical_line',
          label: 'Vertical Line',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.5,
          cue: 'Stack shoulders, hips, and feet in one clean line.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'leg_extension',
          label: 'Leg Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 8,
          weight: 1.1,
          cue: 'Reach strongly through the balls of the feet.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'halasana',
      name: 'Plow Pose',
      sanskritName: 'Halasana',
      category: AsanaCategory.inversion,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'Plow is judged by the hip fold, straight knees, and the quietness of the line.',
      criteria: <PoseCriterion>[
        metric(
          key: 'hip_fold',
          label: 'Hip Fold',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
          ),
          idealAngle: 50,
          tolerance: 18,
          weight: 1.2,
          cue: 'Fold deeply from the hips while protecting the neck.',
          views: sideViews,
        ),
        metric(
          key: 'leg_extension',
          label: 'Leg Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.1,
          cue: 'Keep the legs straight and active overhead.',
          views: sideViews,
        ),
      ],
    ),
    AsanaProfile(
      id: 'adho_mukha_vrksasana',
      name: 'Handstand',
      sanskritName: 'Adho Mukha Vrksasana',
      category: AsanaCategory.inversion,
      recommendedLevel: ParticipantLevel.advanced,
      protocolNote:
          'Competition handstand scoring uses vertical balance, arm lock, and line control.',
      criteria: <PoseCriterion>[
        metric(
          key: 'vertical_line',
          label: 'Vertical Line',
          joints: const JointTriplet(
            PoseLandmarkType.rightWrist,
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightAnkle,
          ),
          idealAngle: 180,
          tolerance: 10,
          weight: 1.5,
          cue: 'Stack wrists, shoulders, hips, and ankles.',
          views: sideViews,
          critical: true,
        ),
        metric(
          key: 'arm_extension',
          label: 'Arm Extension',
          joints: const JointTriplet(
            PoseLandmarkType.rightShoulder,
            PoseLandmarkType.rightElbow,
            PoseLandmarkType.rightWrist,
          ),
          idealAngle: 180,
          tolerance: 8,
          weight: 1.2,
          cue: 'Push strongly through the floor with locked elbows.',
          views: sideViews,
        ),
      ],
    ),
  ];

  static AsanaProfile byId(String id) {
    return all.firstWhere(
      (AsanaProfile asana) => asana.id == id,
      orElse: () => all.first,
    );
  }
}

```

## lib/src/scoring_engine.dart
```dart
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

```

## lib/src/yogadrishti_store.dart
```dart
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

```
