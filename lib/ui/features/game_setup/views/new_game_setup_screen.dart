import 'package:material_ui/material_ui.dart';

import '../../../../app/app_orientation.dart';
import '../../../../app/app_routes.dart';
import '../../../../data/persistence/preferences_repository.dart';
import '../../../../domain/classic_hareeg/models/classic_hareeg_setup.dart';
import '../../../../l10n/app_strings.dart';
import '../../../core/theme/lounge_tokens.dart';
import '../../settings/models/settings_section.dart';
import '../../shared/medallion_backdrop.dart';
import 'setup_choice_guide.dart';

/// Classic Hareeg pre-game setup flow.
///
/// Shows only the rules a player tends to re-decide each game: CPU difficulty,
/// who starts, table strictness, opening requirement, and joker count. Deck
/// count, fifty timer, and visuals live on the Settings screen and are
/// summarised in the "House rules" footer.
class NewGameSetupScreen extends StatefulWidget {
  /// Creates the setup screen.
  const NewGameSetupScreen({required this.preferencesRepository, super.key});

  /// Saved app preferences.
  final PreferencesRepository preferencesRepository;

  @override
  State<NewGameSetupScreen> createState() => _NewGameSetupScreenState();
}

class _NewGameSetupScreenState extends State<NewGameSetupScreen> {
  ClassicHareegSetup _setup = ClassicHareegSetup.defaults();
  GamePreferences _preferences = GamePreferences.defaults();

  @override
  void initState() {
    super.initState();
    AppOrientation.usePortrait();
    _loadPreferences();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      backgroundColor: LoungeTokens.surface,
      appBar: AppBar(title: Text(strings.setupTitle)),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const MedallionBackdrop(
              top: 24,
              right: -54,
              opacity: 0.05,
              size: 210,
            ),
            ListView(
              padding: const EdgeInsets.fromLTRB(
                LoungeTokens.space5,
                LoungeTokens.space4,
                LoungeTokens.space5,
                LoungeTokens.space8,
              ),
              children: [
                _StartChoice<CpuDifficulty>(
                  icon: Icons.smart_toy_outlined,
                  title: strings.cpuDifficulty,
                  segments: [
                    ButtonSegment(
                      value: CpuDifficulty.beginner,
                      label: _SegmentLabel(strings.beginner),
                    ),
                    ButtonSegment(
                      value: CpuDifficulty.casual,
                      label: _SegmentLabel(strings.casual),
                    ),
                    ButtonSegment(
                      value: CpuDifficulty.skilled,
                      label: _SegmentLabel(strings.skilled),
                    ),
                    ButtonSegment(
                      value: CpuDifficulty.expert,
                      label: _SegmentLabel(strings.expert),
                    ),
                  ],
                  value: _setup.cpuDifficulty,
                  onChanged: (value) =>
                      _update(_setup.copyWith(cpuDifficulty: value)),
                  note: strings.cpuDifficultyTagline(_setup.cpuDifficulty),
                  onGuide: _showDifficultyGuide,
                ),
                const SizedBox(height: LoungeTokens.space3),
                _StartChoice<StarterMode>(
                  icon: Icons.flag_outlined,
                  title: strings.firstStarter,
                  segments: [
                    ButtonSegment(
                      value: StarterMode.human,
                      label: _SegmentLabel(strings.youStart),
                    ),
                    ButtonSegment(
                      value: StarterMode.random,
                      label: _SegmentLabel(strings.random),
                    ),
                  ],
                  value: _setup.starterMode,
                  onChanged: (value) =>
                      _update(_setup.copyWith(starterMode: value)),
                ),
                const SizedBox(height: LoungeTokens.space3),
                _StartChoice<TableStrictness>(
                  icon: Icons.gavel_outlined,
                  title: strings.tableStrictnessTitle,
                  segments: [
                    for (final tier in TableStrictness.values)
                      ButtonSegment(
                        value: tier,
                        label: _SegmentLabel(
                          strings.tableStrictnessLabel(tier),
                        ),
                      ),
                  ],
                  value: _setup.tableStrictness,
                  onChanged: (value) =>
                      _update(_setup.copyWith(tableStrictness: value)),
                  note: strings.tableStrictnessDescription(
                    _setup.tableStrictness,
                  ),
                  onGuide: _showStrictnessGuide,
                ),
                const SizedBox(height: LoungeTokens.space3),
                _StartChoice<int>(
                  icon: Icons.timeline_outlined,
                  title: strings.openingRequirement,
                  segments: const [
                    ButtonSegment(value: 51, label: Text('51')),
                    ButtonSegment(value: 75, label: Text('75')),
                  ],
                  value: _setup.openingRequirement,
                  onChanged: (value) =>
                      _update(_setup.copyWith(openingRequirement: value)),
                ),
                const SizedBox(height: LoungeTokens.space3),
                _StartChoice<int>(
                  icon: Icons.casino_outlined,
                  title: strings.jokers,
                  segments: const [
                    ButtonSegment(value: 0, label: Text('0')),
                    ButtonSegment(value: 1, label: Text('1')),
                    ButtonSegment(value: 2, label: Text('2')),
                    ButtonSegment(value: 3, label: Text('3')),
                    ButtonSegment(value: 4, label: Text('4')),
                  ],
                  value: _setup.jokerCount,
                  onChanged: (value) =>
                      _update(_setup.copyWith(jokerCount: value)),
                ),
                const SizedBox(height: LoungeTokens.space6),
                _HouseRulesFooter(
                  deckCount: _setup.deckCount,
                  fiftyTimerSeconds: _setup.fiftyTimerSeconds,
                  onEdit: () => Navigator.of(context).pushNamed(
                    AppRoutes.settings,
                    arguments: const SettingsRouteArguments(
                      initialSection: SettingsSection.tableRules,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      // Start Table is pinned (design contract 9.3) so the call to action is
      // always one tap away however far the options scroll.
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: LoungeTokens.surface,
          border: Border(
            top: BorderSide(color: LoungeTokens.line.withValues(alpha: 0.14)),
          ),
          boxShadow: LoungeTokens.elevationL2,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              LoungeTokens.space5,
              LoungeTokens.space3,
              LoungeTokens.space5,
              LoungeTokens.space4,
            ),
            child: FilledButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).pushReplacementNamed(AppRoutes.table, arguments: _setup),
              icon: const Icon(Icons.table_bar_outlined),
              label: Text(strings.startTable),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showDifficultyGuide() async {
    final strings = context.strings;
    final picked = await showSetupChoiceGuide<CpuDifficulty>(
      context: context,
      title: strings.cpuDifficultyGuideTitle,
      intro: strings.cpuDifficultyGuideIntro,
      selected: _setup.cpuDifficulty,
      entries: [
        for (final difficulty in CpuDifficulty.values)
          SetupGuideEntry(
            value: difficulty,
            icon: switch (difficulty) {
              CpuDifficulty.beginner => Icons.school_outlined,
              CpuDifficulty.casual => Icons.local_cafe_outlined,
              CpuDifficulty.skilled => Icons.psychology_outlined,
              CpuDifficulty.expert => Icons.workspace_premium_outlined,
            },
            name: switch (difficulty) {
              CpuDifficulty.beginner => strings.beginner,
              CpuDifficulty.casual => strings.casual,
              CpuDifficulty.skilled => strings.skilled,
              CpuDifficulty.expert => strings.expert,
            },
            tagline: strings.cpuDifficultyTagline(difficulty),
            traits: strings.cpuDifficultyTraits(difficulty),
          ),
      ],
    );
    if (picked != null && mounted) {
      await _update(_setup.copyWith(cpuDifficulty: picked));
    }
  }

  Future<void> _showStrictnessGuide() async {
    final strings = context.strings;
    final picked = await showSetupChoiceGuide<TableStrictness>(
      context: context,
      title: strings.tableStrictnessGuideTitle,
      intro: strings.tableStrictnessGuideIntro,
      selected: _setup.tableStrictness,
      entries: [
        for (final tier in TableStrictness.values)
          SetupGuideEntry(
            value: tier,
            // The same tier icons as Settings and the strictness lesson.
            icon: switch (tier) {
              TableStrictness.coaching => Icons.assistant_direction_outlined,
              TableStrictness.standard => Icons.route_outlined,
              TableStrictness.strict => Icons.gavel_outlined,
              TableStrictness.table => Icons.table_restaurant_outlined,
            },
            name: strings.tableStrictnessLabel(tier),
            tagline: strings.tableStrictnessDescription(tier),
            traits: strings.tableStrictnessTraits(tier),
          ),
      ],
    );
    if (picked != null && mounted) {
      await _update(_setup.copyWith(tableStrictness: picked));
    }
  }

  Future<void> _update(ClassicHareegSetup setup) async {
    setState(() {
      _setup = setup;
      _preferences = _preferences.copyWith(setup: setup);
    });
    try {
      await widget.preferencesRepository.savePreferences(_preferences);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.strings.couldNotSaveSetup)),
        );
    }
  }

  Future<void> _loadPreferences() async {
    var preferences = GamePreferences.defaults();
    try {
      preferences = await widget.preferencesRepository.loadPreferences();
    } catch (error, stackTrace) {
      debugPrint('Failed to load setup preferences: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
    if (!mounted) {
      return;
    }

    setState(() {
      _preferences = preferences;
      _setup = preferences.setup;
    });
  }
}

/// Segment label kept on one line: on a narrow phone it shrinks a little
/// instead of breaking in the middle of a word.
class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, softWrap: false),
    );
  }
}

class _StartChoice<T> extends StatelessWidget {
  const _StartChoice({
    required this.icon,
    required this.title,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.note,
    this.onGuide,
  });

  final IconData icon;
  final String title;
  final List<ButtonSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final String? note;

  /// Opens the side-by-side guide to every option; null when the choice has
  /// none.
  final VoidCallback? onGuide;

  @override
  Widget build(BuildContext context) {
    // An option card (design contract section 8): the choice sits on a raised
    // panel with its title, rather than as a bare row on the charcoal ground.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LoungeTokens.panel,
        borderRadius: BorderRadius.circular(LoungeTokens.radiusPanel),
        border: Border.all(color: LoungeTokens.line.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(LoungeTokens.space4),
        child: _choiceBody(context),
      ),
    );
  }

  Widget _choiceBody(BuildContext context) {
    final guide = onGuide;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: LoungeTokens.accent),
            const SizedBox(width: LoungeTokens.space2),
            Expanded(child: Text(title, style: LoungeTokens.title)),
            if (guide != null)
              TextButton.icon(
                onPressed: guide,
                style: TextButton.styleFrom(
                  foregroundColor: LoungeTokens.accent,
                  // The theme's buttons fill their row; this one sits
                  // beside the title, so it takes only its own width.
                  minimumSize: const Size(0, LoungeTokens.tapTargetCardShort),
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: LoungeTokens.space2,
                  ),
                  textStyle: const TextStyle(
                    fontFamily: LoungeTokens.uiFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                icon: const Icon(Icons.help_outline, size: 16),
                label: Text(context.strings.setupGuideButton),
              ),
          ],
        ),
        const SizedBox(height: LoungeTokens.space3),
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<T>(
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return LoungeTokens.accent;
                }
                return LoungeTokens.surface.withValues(alpha: 0.74);
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return LoungeTokens.onAccent;
                }
                return LoungeTokens.textPrimary;
              }),
              side: WidgetStateProperty.all(
                BorderSide(color: LoungeTokens.line.withValues(alpha: 0.42)),
              ),
              textStyle: WidgetStateProperty.all(
                const TextStyle(
                  fontFamily: LoungeTokens.uiFamily,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              padding: WidgetStateProperty.all(
                EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width < 420
                      ? LoungeTokens.space1
                      : LoungeTokens.space3,
                  vertical: LoungeTokens.space2,
                ),
              ),
            ),
            showSelectedIcon: false,
            segments: segments,
            selected: {value},
            onSelectionChanged: (selection) => onChanged(selection.first),
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: LoungeTokens.space2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                size: 14,
                color: LoungeTokens.line,
              ),
              const SizedBox(width: LoungeTokens.space2),
              Expanded(child: Text(note!, style: LoungeTokens.bodyMuted)),
            ],
          ),
        ],
      ],
    );
  }
}

class _HouseRulesFooter extends StatelessWidget {
  const _HouseRulesFooter({
    required this.deckCount,
    required this.fiftyTimerSeconds,
    required this.onEdit,
  });

  final int deckCount;
  final int fiftyTimerSeconds;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: LoungeTokens.panel,
        borderRadius: BorderRadius.circular(LoungeTokens.radiusPanel),
        border: Border.all(color: LoungeTokens.line.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          LoungeTokens.space4,
          LoungeTokens.space3,
          LoungeTokens.space2,
          LoungeTokens.space3,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.houseRules, style: LoungeTokens.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    strings.houseRulesSummary(
                      deckCount: deckCount,
                      fiftyTimerSeconds: fiftyTimerSeconds,
                    ),
                    style: LoungeTokens.bodyMuted,
                  ),
                ],
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(LoungeTokens.radiusButton),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: LoungeTokens.space3,
                    vertical: LoungeTokens.space2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.tune,
                        size: 16,
                        color: LoungeTokens.accent,
                      ),
                      const SizedBox(width: LoungeTokens.space2),
                      Text(
                        strings.edit,
                        style: const TextStyle(
                          color: LoungeTokens.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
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
