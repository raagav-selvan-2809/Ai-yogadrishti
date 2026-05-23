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
