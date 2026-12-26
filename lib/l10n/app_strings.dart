import 'package:flutter/widgets.dart';

import '../domain/classic_hareeg/models/classic_hareeg_setup.dart';
import '../domain/classic_hareeg/models/player_seat.dart';
import '../domain/classic_hareeg/models/playing_card.dart';
import 'opponent_names.dart';

export 'opponent_names.dart' show OpponentNames;

/// Locale-aware string catalog for user-facing copy.
///
/// This keeps the existing lightweight catalog shape while making the selected
/// language available through the widget tree. It can still be migrated to
/// generated ARB localizations later without changing most app call sites.
@immutable
class AppStrings {
  const AppStrings._(
    this.languageCode,
    this._values, [
    this._opponents = OpponentNames.none,
  ]);

  /// English strings.
  static const english = AppStrings._('en', _englishValues);

  /// Arabic strings.
  static const arabic = AppStrings._('ar', _arabicValues);

  /// Locales supported by the app shell.
  static const supportedLocales = [Locale('en'), Locale('ar')];

  /// Resolves a string catalog from a stable language code.
  static AppStrings forLanguageCode(String code) {
    return code.toLowerCase().startsWith('ar') ? arabic : english;
  }

  /// Reads the current string catalog from the nearest scope.
  static AppStrings of(BuildContext context) => AppStringsScope.of(context);

  /// Stable locale code.
  final String languageCode;

  final Map<String, String> _values;

  final OpponentNames _opponents;

  /// This catalog with one match's opponent names in it, so [seatLabel] and
  /// every sentence naming a seat use them.
  ///
  /// Surfaces that show one match put the result in an [AppStringsScope];
  /// everything below keeps reading `context.strings`.
  AppStrings withOpponents(OpponentNames opponents) =>
      AppStrings._(languageCode, _values, opponents);

  @override
  bool operator ==(Object other) =>
      other is AppStrings &&
      other.languageCode == languageCode &&
      other._opponents == _opponents;

  @override
  int get hashCode => Object.hash(languageCode, _opponents);

  /// Whether this language should be presented right-to-left.
  bool get isRtl => languageCode == 'ar';

  /// Text direction for the selected language.
  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  String _v(String key) => _values[key] ?? _englishValues[key]!;

  String get appTitle => _v('appTitle');
  String get homeTitle => _v('homeTitle');
  String get newGame => _v('newGame');
  String get continueGame => _v('continueGame');
  String get settings => _v('settings');
  String get rulesHelp => _v('rulesHelp');
  String get noSavedMatch => _v('noSavedMatch');
  String get checkingSavedMatch => _v('checkingSavedMatch');
  String get abandonSavedMatch => _v('abandonSavedMatch');
  String get classicModeDescription => _v('classicModeDescription');
  String get setupTitle => _v('setupTitle');
  String get couldNotSaveSetup => _v('couldNotSaveSetup');
  String get startTable => _v('startTable');
  String get humanSeat => _v('humanSeat');
  String get stock => _v('stock');
  String get discard => _v('discard');
  String get drawStock => _v('drawStock');
  String get takeBackMelds => _v('takeBackMelds');

  /// Short label on the take-back pill beside the hand.
  String get undoTablePlays => _v('undoTablePlays');
  String get settingsTitle => _v('settingsTitle');
  String get helpTitle => _v('helpTitle');
  String get helpIntro => _v('helpIntro');
  String get helpSetupTitle => _v('helpSetupTitle');
  String get helpSetupBody => _v('helpSetupBody');
  String get helpTurnFlowTitle => _v('helpTurnFlowTitle');
  String get helpTurnFlowBody => _v('helpTurnFlowBody');
  String get helpRoundResetTitle => _v('helpRoundResetTitle');
  String get helpRoundResetBody => _v('helpRoundResetBody');
  String get helpOpeningTitle => _v('helpOpeningTitle');
  String get helpOpeningBody => _v('helpOpeningBody');
  String get helpCoversTitle => _v('helpCoversTitle');
  String get helpCoversBody => _v('helpCoversBody');
  String get helpJokersTitle => _v('helpJokersTitle');
  String get helpJokersBody => _v('helpJokersBody');
  String get helpFiftyTitle => _v('helpFiftyTitle');
  String get helpFiftyBody => _v('helpFiftyBody');
  String get helpScoringTitle => _v('helpScoringTitle');
  String get helpScoringBody => _v('helpScoringBody');
  String get helpMistakePresetsTitle => _v('helpMistakePresetsTitle');
  String get helpMistakePresetsBody => _v('helpMistakePresetsBody');
  String get helpPauseResumeTitle => _v('helpPauseResumeTitle');
  String get helpPauseResumeBody => _v('helpPauseResumeBody');
  String get helpPlannedModesTitle => _v('helpPlannedModesTitle');
  String get helpPlannedModesBody => _v('helpPlannedModesBody');
  String get splashTagline => _v('splashTagline');
  String get splashTapToContinue => _v('splashTapToContinue');
  String get scores => _v('scores');
  String get pauseTable => _v('pauseTable');
  String get skipToNextRound => _v('skipToNextRound');
  String get scoresTitle => _v('scoresTitle');
  String get pauseTitle => _v('pauseTitle');
  String get resumeTable => _v('resumeTable');
  String get leaveTable => _v('leaveTable');
  String get pauseInMatchControls => _v('pauseInMatchControls');
  String get motionSpeedLabel => _v('motionSpeedLabel');
  String get fastCpuTurns => _v('fastCpuTurns');
  String get fastCpuTurnsDescription => _v('fastCpuTurnsDescription');
  String get hapticsLabel => _v('hapticsLabel');
  String get hapticsHelp => _v('hapticsHelp');
  String get soundLabel => _v('soundLabel');
  String get soundHelp => _v('soundHelp');
  String get highContrastCards => _v('highContrastCards');
  String get highContrastCardsDescription => _v('highContrastCardsDescription');
  String get aboutLicenses => _v('aboutLicenses');
  String get aboutHeader => _v('aboutHeader');
  String get aboutBody => _v('aboutBody');
  String get whyThisExistsHeader => _v('whyThisExistsHeader');
  String get whyThisExistsBody => _v('whyThisExistsBody');
  String get licensesThemesHeader => _v('licensesThemesHeader');
  String get licensesSoundsHeader => _v('licensesSoundsHeader');
  String get kenneyCasinoAudio => _v('kenneyCasinoAudio');
  String get kenneyCasinoAudioAttribution => _v('kenneyCasinoAudioAttribution');
  String get kenneyCasinoAudioUrl => _v('kenneyCasinoAudioUrl');
  String get licensesFontsHeader => _v('licensesFontsHeader');
  String get fontReemKufiAttribution => _v('fontReemKufiAttribution');
  String get fontPlexArabicAttribution => _v('fontPlexArabicAttribution');
  String get licensesFooter => _v('licensesFooter');
  String get playMeld => _v('playMeld');
  String get sortByRank => _v('sortByRank');
  String get sortBySuit => _v('sortBySuit');
  String get sortManual => _v('sortManual');
  String get sortByRankDescription => _v('sortByRankDescription');
  String get sortBySuitDescription => _v('sortBySuitDescription');
  String get sortManualDescription => _v('sortManualDescription');
  String get tableRules => _v('tableRules');
  String get tableRulesDescription => _v('tableRulesDescription');
  String get deckCount => _v('deckCount');
  String get fiftyTimer => _v('fiftyTimer');
  String get fiftyLapsedFinishOnly => _v('fiftyLapsedFinishOnly');
  String get handSort => _v('handSort');
  String get handSortDescription => _v('handSortDescription');
  String get tableStrictnessTitle => _v('tableStrictnessTitle');
  String get tableStrictnessSectionDescription =>
      _v('tableStrictnessSectionDescription');
  String get strictnessLockedActiveMatch => _v('strictnessLockedActiveMatch');
  String get look => _v('look');
  String get lookDescription => _v('lookDescription');
  String get feel => _v('feel');
  String get feelDescription => _v('feelDescription');

  // Update availability (home prompt, Settings, About).
  /// Home prompt title, e.g. "Version 1.0.0-alpha.13 is available".
  String updateAvailableTitle(String version) =>
      _v('updateAvailableTitle').replaceFirst('{version}', version);

  /// Home prompt subtitle naming the installed version.
  String updateInstalledVersion(String version) =>
      _v('updateInstalledVersion').replaceFirst('{version}', version);
  String get updateDownload => _v('updateDownload');
  String get updateReleaseNotes => _v('updateReleaseNotes');
  String get updateSkipVersion => _v('updateSkipVersion');
  String get updateLater => _v('updateLater');
  String get updateCouldNotOpenLink => _v('updateCouldNotOpenLink');
  String get updatesSectionTitle => _v('updatesSectionTitle');
  String get updatesSectionDescription => _v('updatesSectionDescription');
  String get updateCheckAutomatically => _v('updateCheckAutomatically');
  String get updateCheckAutomaticallyDescription =>
      _v('updateCheckAutomaticallyDescription');
  String get updateAutoCheckOn => _v('updateAutoCheckOn');
  String get updateAutoCheckOff => _v('updateAutoCheckOff');
  String get checkForUpdates => _v('checkForUpdates');
  String get updateChecking => _v('updateChecking');
  String get updateUpToDate => _v('updateUpToDate');
  String get updateCheckFailed => _v('updateCheckFailed');
  String get updateStoreManaged => _v('updateStoreManaged');
  String get updateOpenStore => _v('updateOpenStore');
  String get updateViewOffer => _v('updateViewOffer');
  String get updateVersionUnknown => _v('updateVersionUnknown');
  String get updateEarlierReleasesUnlisted =>
      _v('updateEarlierReleasesUnlisted');
  String get language => _v('language');
  String get languageDescription => _v('languageDescription');
  String get englishLanguage => _v('englishLanguage');
  String get arabicLanguage => _v('arabicLanguage');
  String get tableSurface => _v('tableSurface');
  String get tableSurfaceDescription => _v('tableSurfaceDescription');
  String get themeLockedActiveMatch => _v('themeLockedActiveMatch');
  String get codeRendered => _v('codeRendered');
  String get bundledAsset => _v('bundledAsset');
  String get smallTableReady => _v('smallTableReady');
  String get compactQaPending => _v('compactQaPending');
  String get cpuDifficulty => _v('cpuDifficulty');
  String get beginner => _v('beginner');
  String get casual => _v('casual');
  String get skilled => _v('skilled');
  String get expert => _v('expert');
  String get firstStarter => _v('firstStarter');
  String get youStart => _v('youStart');
  String get random => _v('random');
  String get openingRequirement => _v('openingRequirement');
  String get jokers => _v('jokers');
  String get houseRules => _v('houseRules');
  String get edit => _v('edit');
  String get normal => _v('normal');
  String get fast => _v('fast');
  String get reduced => _v('reduced');
  String get normalMotion => _v('normalMotion');
  String get fastMotion => _v('fastMotion');
  String get reducedMotion => _v('reducedMotion');
  String get normalMotionHint => _v('normalMotionHint');
  String get fastMotionHint => _v('fastMotionHint');
  String get reducedMotionHint => _v('reducedMotionHint');
  String get osReducedMotionHint => _v('osReducedMotionHint');
  String get sandlineLounge => _v('sandlineLounge');
  String get darkFelt => _v('darkFelt');
  String get lightWood => _v('lightWood');
  String get midnightSapphire => _v('midnightSapphire');
  String get crimsonClay => _v('crimsonClay');
  String get close => _v('close');
  String get empty => _v('empty');
  String get matchOver => _v('matchOver');
  String get youWinTheMatch => _v('youWinTheMatch');
  String get newMatchSameSetup => _v('newMatchSameSetup');
  String get wonByFifty => _v('wonByFifty');
  String get wonByFinish => _v('wonByFinish');
  String get returnToMenu => _v('returnToMenu');
  String get leaveMatchTitle => _v('leaveMatchTitle');
  String get leaveMatchBody => _v('leaveMatchBody');
  String get giveUpFiftyTitle => _v('giveUpFiftyTitle');
  String get giveUpFiftyBodyTable => _v('giveUpFiftyBodyTable');
  String get giveUpFiftyBodyPenalty => _v('giveUpFiftyBodyPenalty');
  String get giveUpFiftyConfirm => _v('giveUpFiftyConfirm');
  String get keepTrying => _v('keepTrying');
  String get eliminated => _v('eliminated');
  String get nextNow => _v('nextNow');
  String get menu => _v('menu');
  String get couldNotSaveTable => _v('couldNotSaveTable');
  String get couldNotDiscardSave => _v('couldNotDiscardSave');
  String get archiveRecoveryRequired => _v('archiveRecoveryRequired');
  String get archiveSaveFailed => _v('archiveSaveFailed');
  String get discardDamagedSave => _v('discardDamagedSave');
  String get discardDamagedSaveWarning => _v('discardDamagedSaveWarning');
  String get historyPlacementUnknown => _v('historyPlacementUnknown');
  String get reportTableIssue => _v('reportTableIssue');
  String get exportMatchReport => _v('exportMatchReport');
  String get matchReportShareReady => _v('matchReportShareReady');
  String get matchReportCopyFallback => _v('matchReportCopyFallback');
  String get copyReport => _v('copyReport');
  String get matchReportCopied => _v('matchReportCopied');
  String get matchReportCopyFailed => _v('matchReportCopyFailed');
  String get matchReportConfirmTitle => _v('matchReportConfirmTitle');
  String get matchReportConfirmBody => _v('matchReportConfirmBody');
  String get shareReport => _v('shareReport');
  String get matchReportGenerationFailed => _v('matchReportGenerationFailed');
  String get cpuEast => _v('cpuEast');
  String get cpuNorth => _v('cpuNorth');
  String get cpuWest => _v('cpuWest');
  String get joker => _v('joker');
  String get chooseJokerIdentity => _v('chooseJokerIdentity');
  String get unassignedJoker => _v('unassignedJoker');
  String get unassignedJokerGuided => _v('unassignedJokerGuided');

  // First-run onboarding.
  String get onboardingSkip => _v('onboardingSkip');
  String get onboardingNext => _v('onboardingNext');
  String get onboardingDone => _v('onboardingDone');
  String get onboardingStartPractice => _v('onboardingStartPractice');
  String get onboardingStartPlaying => _v('onboardingStartPlaying');
  String get onboardingWelcomeTitle => _v('onboardingWelcomeTitle');
  String get onboardingWelcomeBody => _v('onboardingWelcomeBody');
  String get onboardingTurnTitle => _v('onboardingTurnTitle');
  String get onboardingTurnBody => _v('onboardingTurnBody');
  String get onboardingLearnTitle => _v('onboardingLearnTitle');
  String get onboardingLearnBody => _v('onboardingLearnBody');
  String get onboardingReadyTitle => _v('onboardingReadyTitle');
  String get onboardingReadyBody => _v('onboardingReadyBody');

  // Guided practice checklist hub.
  String get practiceTitle => _v('practiceTitle');
  String get practiceIntro => _v('practiceIntro');
  String get practiceReplayIntro => _v('practiceReplayIntro');
  String get practiceStatusNotStarted => _v('practiceStatusNotStarted');
  String get practiceStatusSkipped => _v('practiceStatusSkipped');
  String get practiceStatusCompleted => _v('practiceStatusCompleted');
  String get practiceStart => _v('practiceStart');
  String get practiceReplay => _v('practiceReplay');
  String get practiceSkip => _v('practiceSkip');
  String get practiceUnskip => _v('practiceUnskip');
  String get practiceComingSoon => _v('practiceComingSoon');

  /// Gentle nudge when a legal table action is off-script for the step.
  String get practiceFollowStep => _v('practiceFollowStep');

  /// Completion overlay: continue into the pack's next lesson.
  String get practiceNextLesson => _v('practiceNextLesson');
  String get practicePackFundamentalsTitle =>
      _v('practicePackFundamentalsTitle');
  String get practicePackCoreTitle => _v('practicePackCoreTitle');
  String get practicePackTableTitle => _v('practicePackTableTitle');
  String get practicePackFinishTitle => _v('practicePackFinishTitle');
  String get practicePackTableStrictnessTitle =>
      _v('practicePackTableStrictnessTitle');

  /// Checklist progress summary, e.g. "3 of 15 completed".
  String practiceProgress(int completed, int total) => _v(
    'practiceProgress',
  ).replaceFirst('{completed}', '$completed').replaceFirst('{total}', '$total');

  // Guided practice lesson catalog.
  // Fundamentals pack: conceptual reference panels.
  String get practiceCardValuesTitle => _v('practiceCardValuesTitle');
  String get practiceCardValuesSummary => _v('practiceCardValuesSummary');
  String get practiceMeldShapesTitle => _v('practiceMeldShapesTitle');
  String get practiceMeldShapesSummary => _v('practiceMeldShapesSummary');
  String get practiceTheAceTitle => _v('practiceTheAceTitle');
  String get practiceTheAceSummary => _v('practiceTheAceSummary');
  String get practiceTurnRhythmTitle => _v('practiceTurnRhythmTitle');
  String get practiceTurnRhythmSummary => _v('practiceTurnRhythmSummary');
  String get practiceFirstMeldTitle => _v('practiceFirstMeldTitle');
  String get practiceFirstMeldSummary => _v('practiceFirstMeldSummary');
  String get practiceDiscardOpeningTitle => _v('practiceDiscardOpeningTitle');
  String get practiceDiscardOpeningSummary =>
      _v('practiceDiscardOpeningSummary');
  String get practiceBaitDiscardTitle => _v('practiceBaitDiscardTitle');
  String get practiceBaitDiscardSummary => _v('practiceBaitDiscardSummary');
  String get practicePendingDiscardTitle => _v('practicePendingDiscardTitle');
  String get practicePendingDiscardSummary =>
      _v('practicePendingDiscardSummary');
  String get practiceOpeningTitle => _v('practiceOpeningTitle');
  String get practiceOpeningSummary => _v('practiceOpeningSummary');
  String get practiceBenchmarkTitle => _v('practiceBenchmarkTitle');
  String get practiceBenchmarkSummary => _v('practiceBenchmarkSummary');
  String get practiceSequenceCoverTitle => _v('practiceSequenceCoverTitle');
  String get practiceSequenceCoverSummary => _v('practiceSequenceCoverSummary');
  String get practiceSetCoverTitle => _v('practiceSetCoverTitle');
  String get practiceSetCoverSummary => _v('practiceSetCoverSummary');
  String get practiceCoverDiscardTitle => _v('practiceCoverDiscardTitle');
  String get practiceCoverDiscardSummary => _v('practiceCoverDiscardSummary');
  String get practiceJokerIdentityTitle => _v('practiceJokerIdentityTitle');
  String get practiceJokerIdentitySummary => _v('practiceJokerIdentitySummary');
  String get practiceJokerReplacementTitle =>
      _v('practiceJokerReplacementTitle');
  String get practiceJokerReplacementSummary =>
      _v('practiceJokerReplacementSummary');
  String get practiceFinalDiscardTitle => _v('practiceFinalDiscardTitle');
  String get practiceFinalDiscardSummary => _v('practiceFinalDiscardSummary');
  String get practiceNormalFinishTitle => _v('practiceNormalFinishTitle');
  String get practiceNormalFinishSummary => _v('practiceNormalFinishSummary');
  String get practicePerfectHandTitle => _v('practicePerfectHandTitle');
  String get practicePerfectHandSummary => _v('practicePerfectHandSummary');
  String get practiceJokerOutTitle => _v('practiceJokerOutTitle');
  String get practiceJokerOutSummary => _v('practiceJokerOutSummary');
  String get practiceFiftyClaimTitle => _v('practiceFiftyClaimTitle');
  String get practiceFiftyClaimSummary => _v('practiceFiftyClaimSummary');
  String get practiceFiftyScoringTitle => _v('practiceFiftyScoringTitle');
  String get practiceFiftyScoringSummary => _v('practiceFiftyScoringSummary');
  String get practiceStrictnessTitle => _v('practiceStrictnessTitle');
  String get practiceStrictnessSummary => _v('practiceStrictnessSummary');
  String get practiceStrictPenaltyTitle => _v('practiceStrictPenaltyTitle');
  String get practiceStrictPenaltySummary => _v('practiceStrictPenaltySummary');
  String get practiceTablePenaltyTitle => _v('practiceTablePenaltyTitle');
  String get practiceTablePenaltySummary => _v('practiceTablePenaltySummary');

  // Fundamentals reading-panel content.
  String get practiceCardValuesPanelTitle => _v('practiceCardValuesPanelTitle');
  String get practiceCardValuesIntro => _v('practiceCardValuesIntro');
  String get practiceCardValuesNumberHeading =>
      _v('practiceCardValuesNumberHeading');
  String get practiceCardValuesNumberLine => _v('practiceCardValuesNumberLine');
  String get practiceCardValuesFaceHeading =>
      _v('practiceCardValuesFaceHeading');
  String get practiceCardValuesFaceLine => _v('practiceCardValuesFaceLine');
  String get practiceCardValuesOutro => _v('practiceCardValuesOutro');
  String get practiceCardValue2 => _v('practiceCardValue2');
  String get practiceCardValue5 => _v('practiceCardValue5');
  String get practiceCardValue9 => _v('practiceCardValue9');
  String get practiceCardValue10Each => _v('practiceCardValue10Each');

  String get practiceMeldShapesPanelTitle => _v('practiceMeldShapesPanelTitle');
  String get practiceMeldShapesIntro => _v('practiceMeldShapesIntro');
  String get practiceMeldShapesSetHeading => _v('practiceMeldShapesSetHeading');
  String get practiceMeldShapesSetLine => _v('practiceMeldShapesSetLine');
  String get practiceMeldShapesRunHeading => _v('practiceMeldShapesRunHeading');
  String get practiceMeldShapesRunLine => _v('practiceMeldShapesRunLine');
  String get practiceMeldShapesOutro => _v('practiceMeldShapesOutro');
  String get practiceMeldShapesSetCaption => _v('practiceMeldShapesSetCaption');
  String get practiceMeldShapesRunCaption => _v('practiceMeldShapesRunCaption');

  String get practiceTheAcePanelTitle => _v('practiceTheAcePanelTitle');
  String get practiceTheAceIntro => _v('practiceTheAceIntro');
  String get practiceTheAceHighHeading => _v('practiceTheAceHighHeading');
  String get practiceTheAceHighLine => _v('practiceTheAceHighLine');
  String get practiceTheAceLowHeading => _v('practiceTheAceLowHeading');
  String get practiceTheAceLowLine => _v('practiceTheAceLowLine');
  String get practiceTheAceFlipHeading => _v('practiceTheAceFlipHeading');
  String get practiceTheAceFlipLine => _v('practiceTheAceFlipLine');
  String get practiceTheAceOutro => _v('practiceTheAceOutro');
  String get practiceTheAceHighCaption => _v('practiceTheAceHighCaption');
  String get practiceTheAceLowCaption => _v('practiceTheAceLowCaption');
  String get practiceTheAceFlipCaption => _v('practiceTheAceFlipCaption');

  // Rules/Help learning entry points.
  String get helpLearningTitle => _v('helpLearningTitle');
  String get helpLearningBody => _v('helpLearningBody');

  // Practice lesson surface.
  String get practiceLessonCompleteTitle => _v('practiceLessonCompleteTitle');
  String get practiceLessonCompleteBody => _v('practiceLessonCompleteBody');
  String get practiceBackToList => _v('practiceBackToList');
  String get practiceReplayLesson => _v('practiceReplayLesson');

  /// Step position label, e.g. "Step 1 of 2".
  String practiceStepLabel(int step, int total) => _v(
    'practiceStepLabel',
  ).replaceFirst('{step}', '$step').replaceFirst('{total}', '$total');

  // Turn rhythm lesson.
  String get practiceTurnRhythmStep1 => _v('practiceTurnRhythmStep1');
  String get practiceTurnRhythmStep1Done => _v('practiceTurnRhythmStep1Done');
  String get practiceTurnRhythmStep2 => _v('practiceTurnRhythmStep2');
  String get practiceTurnRhythmStep2Hint => _v('practiceTurnRhythmStep2Hint');

  // First meld lesson.
  String get practiceFirstMeldStep2 => _v('practiceFirstMeldStep2');
  String get practiceFirstMeldStep2Hint => _v('practiceFirstMeldStep2Hint');
  String get practiceFirstMeldStep2Done => _v('practiceFirstMeldStep2Done');
  String get practiceFirstMeldStep2Hold => _v('practiceFirstMeldStep2Hold');
  String get practiceFirstMeldStep3 => _v('practiceFirstMeldStep3');

  // Opening from the discard lesson.
  String get practiceDiscardOpeningStep1 => _v('practiceDiscardOpeningStep1');
  String get practiceDiscardOpeningStep1Done =>
      _v('practiceDiscardOpeningStep1Done');
  String get practiceDiscardOpeningStep2 => _v('practiceDiscardOpeningStep2');
  String get practiceDiscardOpeningStep2Hint =>
      _v('practiceDiscardOpeningStep2Hint');
  String get practiceDiscardOpeningStep2Done =>
      _v('practiceDiscardOpeningStep2Done');
  String get practiceDiscardOpeningStep3 => _v('practiceDiscardOpeningStep3');
  String get practiceDiscardOpeningStep3Done =>
      _v('practiceDiscardOpeningStep3Done');
  String get practiceDiscardOpeningStep4 => _v('practiceDiscardOpeningStep4');

  // Bait discard lesson.
  String get practiceBaitStep1 => _v('practiceBaitStep1');
  String get practiceBaitStep1Done => _v('practiceBaitStep1Done');
  String get practiceBaitStep2 => _v('practiceBaitStep2');

  // Opening to 51 lesson.
  String get practiceOpeningStep1 => _v('practiceOpeningStep1');
  String get practiceOpeningStep1Hint => _v('practiceOpeningStep1Hint');
  String get practiceOpeningStep1Done => _v('practiceOpeningStep1Done');
  String get practiceOpeningStep2 => _v('practiceOpeningStep2');
  String get practiceOpeningStep2Done => _v('practiceOpeningStep2Done');
  String get practiceOpeningStep3 => _v('practiceOpeningStep3');

  // Pending discard lesson.
  String get practicePendingStep1 => _v('practicePendingStep1');
  String get practicePendingStep1Done => _v('practicePendingStep1Done');
  String get practicePendingStep2 => _v('practicePendingStep2');
  String get practicePendingStep2Hint => _v('practicePendingStep2Hint');
  String get practicePendingStep2Done => _v('practicePendingStep2Done');
  String get practicePendingStep3 => _v('practicePendingStep3');
  String get practicePendingStep4 => _v('practicePendingStep4');
  String get practicePendingStep4Hint => _v('practicePendingStep4Hint');
  String get practicePendingStep4Done => _v('practicePendingStep4Done');

  // Benchmark pressure lesson.
  String get practiceBenchmarkStep1 => _v('practiceBenchmarkStep1');
  String get practiceBenchmarkStep2 => _v('practiceBenchmarkStep2');
  String get practiceBenchmarkStep2Hint => _v('practiceBenchmarkStep2Hint');
  String get practiceBenchmarkStep2Done => _v('practiceBenchmarkStep2Done');
  String get practiceBenchmarkStep3 => _v('practiceBenchmarkStep3');
  String get practiceBenchmarkStep3Hint => _v('practiceBenchmarkStep3Hint');
  String get practiceBenchmarkStep3Done => _v('practiceBenchmarkStep3Done');
  String get practiceBenchmarkStep4 => _v('practiceBenchmarkStep4');

  // Cover lessons.
  String get practiceSeqCoverStep1 => _v('practiceSeqCoverStep1');
  String get practiceSeqCoverStep1Hint => _v('practiceSeqCoverStep1Hint');
  String get practiceSeqCoverStep1Hold => _v('practiceSeqCoverStep1Hold');
  String get practiceSeqCoverStep1Done => _v('practiceSeqCoverStep1Done');
  String get practiceSeqCoverStep2 => _v('practiceSeqCoverStep2');
  String get practiceSeqCoverStep2Hint => _v('practiceSeqCoverStep2Hint');
  String get practiceSeqCoverStep2Done => _v('practiceSeqCoverStep2Done');
  String get practiceSetCoverStep1 => _v('practiceSetCoverStep1');
  String get practiceSetCoverStep1Hint => _v('practiceSetCoverStep1Hint');
  String get practiceSetCoverStep1Done => _v('practiceSetCoverStep1Done');
  String get practiceCoverFinishStep => _v('practiceCoverFinishStep');
  String get practiceCoverBlockStep1 => _v('practiceCoverBlockStep1');
  String get practiceCoverBlockStep1Hint => _v('practiceCoverBlockStep1Hint');

  // Joker lessons.
  String get practiceJokerIdentityStep1 => _v('practiceJokerIdentityStep1');
  String get practiceJokerIdentityStep1Hint =>
      _v('practiceJokerIdentityStep1Hint');
  String get practiceJokerIdentityStep1Done =>
      _v('practiceJokerIdentityStep1Done');
  String get practiceJokerReplaceStep1 => _v('practiceJokerReplaceStep1');
  String get practiceJokerReplaceStep1Hint =>
      _v('practiceJokerReplaceStep1Hint');
  String get practiceJokerReplaceStep1Done =>
      _v('practiceJokerReplaceStep1Done');
  String get practiceJokerReplaceStep2 => _v('practiceJokerReplaceStep2');
  String get practiceJokerReplaceStep2Hint =>
      _v('practiceJokerReplaceStep2Hint');
  String get practiceJokerReplaceStep2Hold =>
      _v('practiceJokerReplaceStep2Hold');

  // Final discard lesson.
  String get practiceFinalDiscardStep1 => _v('practiceFinalDiscardStep1');
  String get practiceFinalDiscardStep1Hint =>
      _v('practiceFinalDiscardStep1Hint');
  String get practiceFinalDiscardStep1Done =>
      _v('practiceFinalDiscardStep1Done');
  String get practiceFinalDiscardStep2 => _v('practiceFinalDiscardStep2');
  String get practiceFinalDiscardCompletion =>
      _v('practiceFinalDiscardCompletion');

  // Normal finish lesson.
  String get practiceNormalFinishStep1 => _v('practiceNormalFinishStep1');
  String get practiceNormalFinishStep1Done =>
      _v('practiceNormalFinishStep1Done');
  String get practiceNormalFinishStep2 => _v('practiceNormalFinishStep2');
  String get practiceNormalFinishStep2Hint =>
      _v('practiceNormalFinishStep2Hint');
  String get practiceNormalFinishStep3 => _v('practiceNormalFinishStep3');
  String get practiceNormalFinishCompletion =>
      _v('practiceNormalFinishCompletion');

  // Perfect-hand finish lesson. The hand stages every set without ever
  // reaching the 51 opening; laying the whole hand finishes outright.
  String get practicePerfectHandTwos => _v('practicePerfectHandTwos');
  String get practicePerfectHandTwosHint => _v('practicePerfectHandTwosHint');
  String get practicePerfectHandTwosDone => _v('practicePerfectHandTwosDone');
  String get practicePerfectHandThrees => _v('practicePerfectHandThrees');
  String get practicePerfectHandThreesHint =>
      _v('practicePerfectHandThreesHint');
  String get practicePerfectHandThreesDone =>
      _v('practicePerfectHandThreesDone');
  String get practicePerfectHandFours => _v('practicePerfectHandFours');
  String get practicePerfectHandFoursHint => _v('practicePerfectHandFoursHint');
  String get practicePerfectHandFoursDone => _v('practicePerfectHandFoursDone');
  String get practicePerfectHandFives => _v('practicePerfectHandFives');
  String get practicePerfectHandFivesHint => _v('practicePerfectHandFivesHint');
  String get practicePerfectHandFivesDone => _v('practicePerfectHandFivesDone');
  String get practicePerfectHandStep2 => _v('practicePerfectHandStep2');
  String get practicePerfectHandCompletion =>
      _v('practicePerfectHandCompletion');

  // Joker final-discard lesson.
  String get practiceJokerOutStep1 => _v('practiceJokerOutStep1');
  String get practiceJokerOutStep1Hint => _v('practiceJokerOutStep1Hint');
  String get practiceJokerOutStep1Done => _v('practiceJokerOutStep1Done');
  String get practiceJokerOutStep2 => _v('practiceJokerOutStep2');
  String get practiceJokerOutStep2Hint => _v('practiceJokerOutStep2Hint');
  String get practiceJokerOutCompletion => _v('practiceJokerOutCompletion');

  // Fifty lessons.
  String get practiceFiftyClaimStep1 => _v('practiceFiftyClaimStep1');
  String get practiceFiftyClaimStep1Hint => _v('practiceFiftyClaimStep1Hint');
  String get practiceFiftyClaimStep2 => _v('practiceFiftyClaimStep2');
  String get practiceFiftyClaimStep2Hint => _v('practiceFiftyClaimStep2Hint');
  String get practiceFiftyClaimStep2Done => _v('practiceFiftyClaimStep2Done');
  String get practiceFiftyClaimStep3 => _v('practiceFiftyClaimStep3');
  String get practiceFiftyClaimStep4 => _v('practiceFiftyClaimStep4');
  String get practiceFiftyClaimCompletion => _v('practiceFiftyClaimCompletion');
  String get practiceFiftyScoringStep1 => _v('practiceFiftyScoringStep1');
  String get practiceFiftyScoringStep2 => _v('practiceFiftyScoringStep2');
  String get practiceFiftyScoringStep2Hint =>
      _v('practiceFiftyScoringStep2Hint');
  String get practiceFiftyScoringStep3 => _v('practiceFiftyScoringStep3');
  String get practiceFiftyMissed => _v('practiceFiftyMissed');
  String get practiceRestartLesson => _v('practiceRestartLesson');

  String get practiceFiftyScoringCompletion =>
      _v('practiceFiftyScoringCompletion');

  // "How a match is won" reading panel.
  String get practiceMatchWinTitle => _v('practiceMatchWinTitle');
  String get practiceMatchWinSummary => _v('practiceMatchWinSummary');
  String get practiceMatchWinIntro => _v('practiceMatchWinIntro');
  String get practiceMatchWinPointsHeading =>
      _v('practiceMatchWinPointsHeading');
  String get practiceMatchWinPointsLine => _v('practiceMatchWinPointsLine');
  String get practiceMatchWinOutHeading => _v('practiceMatchWinOutHeading');
  String get practiceMatchWinOutLine => _v('practiceMatchWinOutLine');
  String get practiceMatchWinStarterHeading =>
      _v('practiceMatchWinStarterHeading');
  String get practiceMatchWinStarterLine => _v('practiceMatchWinStarterLine');
  String get practiceMatchWinDrawHeading => _v('practiceMatchWinDrawHeading');
  String get practiceMatchWinDrawLine => _v('practiceMatchWinDrawLine');
  String get practiceMatchWinDrawAfterLine =>
      _v('practiceMatchWinDrawAfterLine');
  String get practiceMatchWinOutro => _v('practiceMatchWinOutro');

  // "Asking for a reset" reading panel.
  String get practiceRoundResetTitle => _v('practiceRoundResetTitle');
  String get practiceRoundResetSummary => _v('practiceRoundResetSummary');
  String get practiceRoundResetIntro => _v('practiceRoundResetIntro');
  String get practiceRoundResetPairsHeading =>
      _v('practiceRoundResetPairsHeading');
  String get practiceRoundResetPairsLine => _v('practiceRoundResetPairsLine');
  String get practiceRoundResetJokerHeading =>
      _v('practiceRoundResetJokerHeading');
  String get practiceRoundResetJokerLine => _v('practiceRoundResetJokerLine');
  String get practiceRoundResetVoteHeading =>
      _v('practiceRoundResetVoteHeading');
  String get practiceRoundResetVoteLine => _v('practiceRoundResetVoteLine');
  String get practiceRoundResetAfterHeading =>
      _v('practiceRoundResetAfterHeading');
  String get practiceRoundResetAfterLine => _v('practiceRoundResetAfterLine');
  String get practiceRoundResetRefusedLine =>
      _v('practiceRoundResetRefusedLine');
  String get practiceRoundResetOutro => _v('practiceRoundResetOutro');

  // "Keep a cover for a Fifty" lesson.
  String get practiceFiftyCoverTitle => _v('practiceFiftyCoverTitle');
  String get practiceFiftyCoverSummary => _v('practiceFiftyCoverSummary');
  String get practiceFiftyCoverStep1 => _v('practiceFiftyCoverStep1');
  String get practiceFiftyCoverStep2 => _v('practiceFiftyCoverStep2');
  String get practiceFiftyCoverStep2Hint => _v('practiceFiftyCoverStep2Hint');
  String get practiceFiftyCoverStep2Done => _v('practiceFiftyCoverStep2Done');
  String get practiceFiftyCoverStep3 => _v('practiceFiftyCoverStep3');
  String get practiceFiftyCoverStep3Hint => _v('practiceFiftyCoverStep3Hint');
  String get practiceFiftyCoverStep4 => _v('practiceFiftyCoverStep4');
  String get practiceFiftyCoverStep4Hint => _v('practiceFiftyCoverStep4Hint');
  String get practiceFiftyCoverCompletion => _v('practiceFiftyCoverCompletion');

  // Strictness tier explainer.
  String get practiceTiersIntro => _v('practiceTiersIntro');
  String get practiceTiersGotIt => _v('practiceTiersGotIt');
  String get practiceTierCoachingBody => _v('practiceTierCoachingBody');
  String get practiceTierStandardBody => _v('practiceTierStandardBody');
  String get practiceTierStrictBody => _v('practiceTierStrictBody');
  String get practiceTierTableBody => _v('practiceTierTableBody');

  // Strict / Table penalty demos. The same trapped-cover throw the table
  // mechanics pack blocked, now offered as a paid mistake on the stricter
  // tiers.
  String get practiceStrictPenaltyStep1 => _v('practiceStrictPenaltyStep1');
  String get practiceStrictPenaltyStep1Hint =>
      _v('practiceStrictPenaltyStep1Hint');
  String get practiceStrictPenaltyStep1Done =>
      _v('practiceStrictPenaltyStep1Done');
  String get practiceStrictPenaltyCompletion =>
      _v('practiceStrictPenaltyCompletion');
  String get practiceTablePenaltyStep1 => _v('practiceTablePenaltyStep1');
  String get practiceTablePenaltyStep1Hint =>
      _v('practiceTablePenaltyStep1Hint');
  String get practiceTablePenaltyStep1Done =>
      _v('practiceTablePenaltyStep1Done');
  String get practiceTablePenaltyCompletion =>
      _v('practiceTablePenaltyCompletion');

  String get turn => isRtl ? 'الدور' : 'Turn';
  String get starter => isRtl ? 'البداية' : 'Starter';
  String get out => isRtl ? 'خارج' : 'Out';
  String get roundDrawn => isRtl ? 'الجولة تعادلت' : 'Round drawn';
  String get roundScore => isRtl ? 'نقاط الجولة' : 'Round score';
  String get openMeld => isRtl ? 'افتح مجموعة' : 'Open meld';
  String get meld => isRtl ? 'مجموعة' : 'Meld';
  String get openNeed => isRtl ? 'تحتاج افتتاح' : 'Open need';
  String get collapseMeld => isRtl ? 'اطو المجموعة' : 'Collapse meld';
  String get expandMeld => isRtl ? 'وسع المجموعة' : 'Expand meld';
  String get takeThisMeldBack =>
      isRtl ? 'استرجع هذه المجموعة' : 'Take this meld back';
  String get playSelectedMeld =>
      isRtl ? 'العب المجموعة المحددة' : 'Play selected meld';
  String get faceDownCard => isRtl ? 'ورقة مقلوبة' : 'Face-down card';
  String get offlineFirst => isRtl ? 'يعمل دون اتصال' : 'Offline-first';
  String get noAdsOrPaidLocks =>
      isRtl ? 'بدون إعلانات أو أقفال مدفوعة' : 'No ads or paid locks';
  String get licenseNotDeclared =>
      isRtl ? 'لم يعلن الترخيص.' : 'License not declared.';

  // -- Coaching tier hints --------------------------------------------------
  // Copy for the proactive coaching layer. Cover and joker advice is framed
  // as a positive "keep" hint; only the defensive-discard insight is framed
  // as something to avoid (it is a legal move). EN reviewed; AR drafted and
  // pending owner review (issue #54, label 🙋 hitl).

  /// Eyebrow label shown on every coach callout.
  String get coachLabel => isRtl ? 'المدرب' : 'Coach';

  /// "Coaching tips" toggle title (pause overlay + settings).
  String get coachingTips => isRtl ? 'تلميحات التدريب' : 'Coaching tips';

  /// "Coaching tips" toggle subtitle.
  String get coachingTipsDescription => isRtl
      ? 'أظهر تلميحات حسب الموقف وأبرِز الأوراق التي تشير إليها (وضع التدريب فقط).'
      : 'Show contextual hints and ring the cards they point to (coaching tier only).';

  /// Generic noun used when a referenced card has no resolved identity.
  String get coachThisCard => isRtl ? 'هذه الورقة' : 'this card';

  String get coachFinishTitle => isRtl ? 'يمكنك الفوز' : 'You can win';

  String get coachFinishBody => isRtl
      ? 'أفرِغ يدك هذا الدور لتفوز بالجولة.'
      : 'Empty your hand this turn to win the round.';

  /// Full finish with an explicit plan: lay every highlighted group (fresh
  /// melds and covers), then throw the named final discard. The final discard
  /// is exempt from the cover block, so it may name a card that normally
  /// cannot leave the hand.
  String coachFinishPlanBody(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? 'انزِل الأوراق المميّزة على الطاولة، ثم ارمِ $name لتفوز بالجولة.'
        : 'Lay the highlighted cards on the table, then throw the $name to '
              'win the round.';
  }

  /// Appended to [coachFinishPlanBody] when the seat has not opened: the
  /// full-hand finish doubles as its opening.
  String get coachFinishOpensSuffix => isRtl
      ? 'وهذا يُحسب افتتاحك أيضًا — إنهاء اليد كاملة يتجاوز شرط الافتتاح.'
      : 'This counts as your opening too — finishing your whole hand bypasses '
            'the benchmark.';

  String get coachFiftyTitle => isRtl ? 'خمسين!' : 'Khamsin!';

  String coachFiftyBody(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? 'طالِب بالخمسين على $name.'
        : 'Claim the Fifty on the $name.';
  }

  String get coachOpenNowTitle =>
      isRtl ? 'يمكنك الافتتاح الآن' : 'You can open now';

  String get coachOpenNowBody => isRtl
      ? 'هذه الأوراق تحقق قيمة الافتتاح. انزِلها على الطاولة.'
      : 'These cards meet the opening value. Lay them on the table.';

  String get coachOpeningProgressTitle =>
      isRtl ? 'تتقدّم نحو الافتتاح' : 'Building toward opening';

  String coachOpeningProgressBody({
    required int requirement,
    required int best,
    required int shortfall,
  }) {
    return isRtl
        ? 'أفضل مجموعة لديك بقيمة $best. تحتاج $requirement للافتتاح، باقٍ $shortfall.'
        : 'Your best meld is worth $best. You need $requirement to open, $shortfall more to go.';
  }

  String coachOpeningProgressNoMeldBody(int requirement) {
    return isRtl
        ? 'تحتاج $requirement للافتتاح. ابدأ بتجميع مجموعة بهذه القيمة.'
        : 'You need $requirement to open. Start gathering a meld worth that much.';
  }

  /// Appended to the opening-progress hint when a discard is also recommended,
  /// so one hint says both what to keep and what to throw.
  String coachDiscardToBuildSuffix(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? 'ارمِ $name لمواصلة البناء.'
        : 'Discard the $name to keep building.';
  }

  String get coachPlayMeldTitle =>
      isRtl ? 'يمكنك إنزال مجموعة' : 'You can lay down a meld';

  String get coachPlayMeldBody => isRtl
      ? 'هذه الأوراق تكوّن مجموعة قانونية. أنزلها الآن، أو احتفظ بها لتكبيرها أو للتحضير لخمسين.'
      : 'These cards form a legal meld. Lay them down now, or hold them to build '
            'a bigger meld or set up a Fifty.';

  /// Appended to the play-meld hint when a loose card can ALSO be laid off as a
  /// cover this turn, so one hint shows both plays.
  String coachPlayMeldAlsoCoverSuffix(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? 'ويمكنك أيضًا لعب $name كتغطية على المجموعة المميّزة.'
        : 'You can also lay the $name onto the highlighted meld.';
  }

  String get coachPickupTitle => isRtl ? 'خذ ورقة الرمي' : 'Take the discard';

  String coachPickupBody(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? 'أخذ $name يكمل إحدى مجموعاتك.'
        : 'Taking the $name completes one of your melds.';
  }

  String get coachDiscardTitle => isRtl ? 'أنهِ دورك' : 'End your turn';

  String coachDiscardBody(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? '$name هي أقل ورقة فائدة لك، ارمِها لإنهاء دورك.'
        : 'The $name is your least useful card, so discard it to end your turn.';
  }

  String get coachDrawTitle => isRtl ? 'اسحب ورقة' : 'Draw a card';

  String get coachDrawBody => isRtl
      ? 'لا توجد حركة أفضل الآن. اسحب من مجموعة السحب وواصل.'
      : 'No stronger move right now. Draw from the stock and carry on.';

  /// Draw hint for an unopened seat whose hand ALREADY meets the opening
  /// value: the draw still comes first, opening is the next step.
  String get coachDrawBodyCanOpen => isRtl
      ? 'اسحب ورقة أولًا — يدك تحقق قيمة الافتتاح بالفعل، ويمكنك إنزالها بعد السحب.'
      : 'Draw first — your hand already meets the opening value, so you can '
            'lay it down right after.';

  /// Draw hint for an unopened seat: the draw instruction with the opening
  /// progress folded in so the shortfall is not lost behind the draw advice.
  String coachDrawBodyWithProgress({
    required int best,
    required int shortfall,
  }) {
    return isRtl
        ? 'اسحب من مجموعة السحب لتقترب من الافتتاح. أفضل مجموعة لديك بقيمة $best، باقٍ $shortfall.'
        : 'Draw from the stock to build toward opening. Your best meld is worth $best, $shortfall to go.';
  }

  String get coachPlayCoverTitle => isRtl ? 'العب التغطية' : 'Lay it off';

  String coachPlayCoverBody(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? 'العب $name على المجموعة المميّزة على الطاولة، ثم أنهِ دورك برمي ورقة.'
        : 'Play the $name onto the highlighted meld, then discard to end your '
              'turn.';
  }

  /// Finish-by-cover: covering every highlighted card empties the hand and wins
  /// the round. Reuses [coachFinishTitle] ("You can win").
  String get coachCoverFinishBody => isRtl
      ? 'غطِّ هذه الأوراق على المجموعات المميّزة لتفرِغ يدك وتفوز.'
      : 'Cover these onto the highlighted melds to empty your hand and win.';

  /// Several independent covers are available; the player can lay one off and
  /// still play or discard the other(s).
  String get coachCoverChoiceBody => isRtl
      ? 'أيّ منها يصلح: غطِّ بإحداها، والعب أو ارمِ الأخرى.'
      : 'Either works — cover with one, and play or discard the other.';

  /// Narrated cover hold, appended to the discard hint: the named card fits a
  /// table meld but the brain keeps it for the Fifty development posture.
  String coachHoldCoverFiftySuffix(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? 'يمكن لـ$name تغطية المجموعة المميّزة، لكن أمسِكها — يدك تبني نحو خمسين، وتغطيتها الآن تضيّع ذلك.'
        : 'The $name could cover the highlighted meld, but hold it — your '
              'hand is building toward a Fifty, and covering it away gives '
              'that up.';
  }

  /// Narrated cover hold: the named card extends the player's OWN table run,
  /// so there is no rush to lay it off.
  String coachHoldCoverOwnRunSuffix(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? '$name تمدّ مجموعتك أنت على الطاولة — لا استعجال؛ الإمساك بها يبقي خياراتك مفتوحة.'
        : 'The $name extends your own run on the table — no rush to lay it '
              'off; holding it keeps your options open.';
  }

  /// Narrated cover hold: the legal cover is a joker, the strongest finish
  /// asset — never burned on a plain cover.
  String get coachHoldCoverJokerSuffix => isRtl
      ? 'يمكن لجوكرك تغطية المجموعة المميّزة، لكن لا تحرق الجوكر في تغطية — إنه أقوى ورقة لإنهاء يدك.'
      : 'Your joker could cover the highlighted meld, but never burn a joker '
            'on a cover — it is your strongest finish card.';

  String get coachJokerTitle => isRtl ? 'استعِد الجوكر' : 'Reclaim your joker';

  String coachJokerBody(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    // Action hint, not a keep hint: it tells the player to make the swap now,
    // and the ring on the hand card + table meld points at where.
    return isRtl
        ? 'استخدم $name لاستبدال الجوكر في المجموعة المميّزة على الطاولة.'
        : 'Use your $name to swap in for the joker in the highlighted meld.';
  }

  /// Appended to the joker-swap hint when the swap card also anchors a
  /// playable in-hand meld: swap first — the meld still works with the freed
  /// joker, while melding first burns the swap.
  String get coachJokerSwapMeldSuffix => isRtl
      ? 'بدّل أولًا — مجموعتك تبقى صالحة والجوكر يحلّ مكان الورقة، أما إنزال المجموعة أولًا فيضيّع التبديل.'
      : 'Swap first — your meld still works with the joker in that card\'s '
            'place, while melding first burns the swap.';

  /// Appended to a discard-carrying hint when the obvious throw is materially
  /// dangerous: an opponent has been deliberately picking up matching cards.
  String coachAvoidCollectingSuffix({
    required CardIdentity? card,
    required PlayerSeat opponent,
    CardRank? rank,
    CardSuit? suit,
  }) {
    final name = card != null ? cardName(card) : coachThisCard;
    final who = seatLabel(opponent);
    final String target;
    if (rank != null) {
      target = isRtl ? rankWord(rank) : '${rankWord(rank)}s';
    } else if (suit != null) {
      target = suitWord(suit);
    } else {
      target = isRtl ? 'أوراق مشابهة' : 'cards like it';
    }
    return isRtl
        ? 'أمسِك $name — تكرّر أخذ $target من جانب $who.'
        : 'Hold back the $name — $who has been picking up $target.';
  }

  /// Appended to a discard-carrying hint when the obvious throw slots straight
  /// onto an opponent's visible run on the table.
  String coachAvoidRunEndSuffix({
    required CardIdentity? card,
    required PlayerSeat opponent,
  }) {
    final name = card != null ? cardName(card) : coachThisCard;
    final who = seatLabel(opponent);
    return isRtl
        ? 'أمسِك $name — فهي تمتد مباشرة على مجموعة $who.'
        : 'Hold back the $name — it fits straight onto $who\'s run.';
  }

  String get coachTakeAndFinishTitle =>
      isRtl ? 'خذها وافز' : 'Take it and finish';

  String coachTakeAndFinishBody(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? 'لا نافذة خمسين الآن، لكن أخذ $name لا يزال يُنهي يدك بالنتيجة العادية −1.'
        : 'No Fifty window, but taking the $name still finishes your hand for '
              'the normal −1.';
  }

  String get coachFiftyHoldTitle =>
      isRtl ? 'فكّر في الخمسين' : 'Worth holding for a Fifty';

  /// Fifty-hold explanation when the PLAYER is the high-score seat.
  String coachFiftyHoldSelfBody(int score) {
    return isRtl
        ? 'يمكنك الفوز الآن (−1). الإمساك من أجل خمسين يدفع −3 — مهم وأنت على $score نقطة.'
        : 'You can finish now (−1). Holding for a Fifty pays −3 — big while '
              'you sit at $score points.';
  }

  /// Fifty-hold explanation naming the punishable seat: the opponent whose
  /// discard the claim would take — the seat playing immediately before the
  /// player — never an arbitrary high scorer elsewhere at the table.
  String coachFiftyHoldTargetBody({
    required PlayerSeat opponent,
    required int score,
  }) {
    final who = seatLabel(opponent);
    return isRtl
        ? 'يمكنك الفوز الآن (−1). خمسين على رمية $who القادمة تمنحك −3 وتضيف +3 إلى نقاط $who ($score الآن).'
        : 'You can finish now (−1). A Fifty on $who\'s next discard pays you '
              '−3 and hits them with +3 — they already sit at $score points.';
  }

  /// Appended to the Fifty-hold hint: the odds the weighed bet saw, so the
  /// player can judge the gamble instead of taking it on faith.
  String coachFiftyHoldOdds({
    required int fiftyPercent,
    required int caughtPercent,
    required int cardsKept,
  }) {
    return isRtl
        ? 'حتى دورك القادم: نحو $fiftyPercent٪ أن تأتي الخمسين، ونحو $caughtPercent٪ أن يُنهي أحدهم قبلها فتأخذ +$cardsKept.'
        : 'Before your next turn: about $fiftyPercent% the Fifty comes, '
              'about $caughtPercent% someone goes out first and you take '
              '+$cardsKept.';
  }

  /// Appended to the Fifty-hold hint: the throw that keeps the hold alive and
  /// ends the turn. Names a legal plain discard (a cover-blocked card is never
  /// recommended here), after any cards the hold lays first ([layFirst]).
  String coachFiftyHoldDiscardSuffix(
    CardIdentity? card, {
    List<CardIdentity?> layFirst = const [],
  }) {
    final name = card != null ? cardName(card) : coachThisCard;
    if (layFirst.isNotEmpty) {
      final laid = [
        for (final card in layFirst)
          card != null ? cardName(card) : coachThisCard,
      ];
      return isRtl
          ? 'لمواصلة الانتظار، انزل ${laid.join('، ')} أولًا ثم ارمِ $name.'
          : 'To keep waiting, lay the ${_listJoin(laid)} first, then throw '
                'the $name.';
    }
    return isRtl
        ? 'لمواصلة الانتظار، ارمِ $name.'
        : 'To keep waiting, throw the $name.';
  }

  static String _listJoin(List<String> items) => switch (items.length) {
    1 => items.single,
    2 => '${items.first} and ${items.last}',
    _ => '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}',
  };

  String get coachScoreSelfTitle => isRtl ? 'انتبه لنقاطك' : 'Watch your score';

  String coachScoreSelfBody({required int score, required int threshold}) {
    return isRtl
        ? 'أنت على $score نقطة و$threshold تُقصيك. افضّل الإنهاء السريع وخفّف يدك.'
        : 'You are at $score points and $threshold eliminates you. Favor the '
              'quick finish and keep your hand light.';
  }

  String get coachScoreTargetTitle => isRtl ? 'اضغط الآن' : 'Press the lead';

  String coachScoreTargetBody({
    required PlayerSeat opponent,
    required int score,
  }) {
    final who = seatLabel(opponent);
    return isRtl
        ? '$who على $score نقطة — إنهاؤك هذه الجولة قد يعني إقصاء $who من المباراة.'
        : '$who is at $score points — finishing this round could eliminate '
              'them.';
  }

  String get coachStockLowTitle =>
      isRtl ? 'مجموعة السحب تنفد' : 'Stock is running out';

  String coachStockLowBody(int count) {
    return isRtl
        ? 'بقي $count ورقات فقط. صرّف أوراقك على الطاولة — إن نفد السحب دون فوز فالجولة تعادل.'
        : 'Only $count cards left to draw. Shed into the table — if the stock '
              'empties with no finish, the round is a draw.';
  }

  String get coachOpponentCloseTitle =>
      isRtl ? 'أحدهم يوشك أن يُنهي' : 'Someone is nearly done';

  String coachOpponentCloseBody({
    required PlayerSeat opponent,
    required int count,
  }) {
    final who = seatLabel(opponent);
    final cards = isRtl
        ? (count == 1 ? 'ورقة واحدة' : '$count ورقات')
        : (count == 1 ? 'one card' : '$count cards');
    return isRtl
        ? 'لدى $who $cards فقط. كل ورقة في يدك تُحسب عليك إذا انتهت الجولة.'
        : '$who is down to $cards. Every card you still hold scores against '
              'you if they finish.';
  }

  String get coachBenchmarkTitle => isRtl ? 'رُفع الحد' : 'The bar was raised';

  String coachBenchmarkBody({
    required PlayerSeat owner,
    required int requirement,
  }) {
    final who = seatLabel(owner);
    return isRtl
        ? 'صار حد الافتتاح $requirement بعد لعب $who — وقد يرتفع أكثر حتى يفتتح لاعب آخر.'
        : '$who raised the opening requirement to $requirement — and can keep '
              'raising it until a second player opens.';
  }

  String get coachBaitTitle => isRtl ? 'اتركها' : 'Let it lie';

  String coachBaitBody(CardIdentity? card) {
    final name = card != null ? cardName(card) : coachThisCard;
    return isRtl
        ? '$name تناسب يدك، لكنها لا توصلك لقيمة الافتتاح. أخذها الآن يكشف خطتك فقط.'
        : 'The $name fits your hand, but it cannot reach the opening value. '
              'Taking it now only reveals your plan.';
  }

  String decksValue(int value) => isRtl ? '$value رزم' : '$value decks';

  String fiftySecondsValue(int value) => isRtl ? '$value ثوان' : '${value}s';

  String houseRulesSummary({
    required int deckCount,
    required int fiftyTimerSeconds,
  }) {
    if (isRtl) {
      return '$deckCount رزم  ·  $fiftyTimerSeconds ثوان للخمسين';
    }
    return '$deckCount decks  ·  ${fiftyTimerSeconds}s fifty';
  }

  // --- match history and statistics ------------------------------------

  String get historyTitle => _v('historyTitle');
  String get historyMenuLabel => _v('historyMenuLabel');
  String get historyEmptyTitle => _v('historyEmptyTitle');
  String get historyEmptyBody => _v('historyEmptyBody');
  String get historyLoadFailedRetryableTitle =>
      _v('historyLoadFailedRetryableTitle');
  String get historyLoadFailedRetryableBody =>
      _v('historyLoadFailedRetryableBody');
  String get historyLoadFailedCorruptTitle =>
      _v('historyLoadFailedCorruptTitle');
  String get historyLoadFailedCorruptBody => _v('historyLoadFailedCorruptBody');
  String get historyRetry => _v('historyRetry');
  String get historyCancel => _v('historyCancel');
  String get historyDelete => _v('historyDelete');
  String get historyDeleteTooltip => _v('historyDeleteTooltip');
  String get historyDeleteConfirmTitle => _v('historyDeleteConfirmTitle');
  String get historyDeleteConfirmBody => _v('historyDeleteConfirmBody');
  String get historyDeleteFailedRetryable => _v('historyDeleteFailedRetryable');
  String get historyDeleteFailedCorrupt => _v('historyDeleteFailedCorrupt');
  String get historyReplayAvailable => _v('historyReplayAvailable');
  String get historyReplayUnavailable => _v('historyReplayUnavailable');

  // --- replay viewer -----------------------------------------------------

  String get replayTitle => _v('replayTitle');

  /// Leaves the replay. Shown in the short layout, which has no app bar.
  String get replayBack => _v('replayBack');
  String get replayLoading => _v('replayLoading');
  String get replayFirst => _v('replayFirst');
  String get replayPrevious => _v('replayPrevious');
  String get replayNext => _v('replayNext');
  String get replayLast => _v('replayLast');
  String get replayPreviousRound => _v('replayPreviousRound');
  String get replayNextRound => _v('replayNextRound');
  String get replaySeek => _v('replaySeek');
  String get replayDeal => _v('replayDeal');
  String get replayRetry => _v('replayRetry');
  String replayLoadingFrames(int count) => languageCode == 'ar'
      ? 'تمت إعادة بناء $count خطوة'
      : '$count steps rebuilt';
  String get replayUnavailableTitle => _v('replayUnavailableTitle');
  String get replayReasonDataUnusable => _v('replayReasonDataUnusable');
  String get replayReasonReconstructionFailed =>
      _v('replayReasonReconstructionFailed');
  String get replayReasonMetadataInvalid => _v('replayReasonMetadataInvalid');
  String get replayLoadFailedRetryable => _v('replayLoadFailedRetryable');
  String get replayLoadFailedCorrupt => _v('replayLoadFailedCorrupt');
  String get replayCoachTitle => _v('replayCoachTitle');
  String get replayCoachQuiet => _v('replayCoachQuiet');
  String get replayCoachNothingToReview => _v('replayCoachNothingToReview');
  String get replayVerbosityNarrateAll => _v('replayVerbosityNarrateAll');
  String get replayVerbosityLabel => _v('replayVerbosityLabel');
  String get replayVerbosityKeyMoments => _v('replayVerbosityKeyMoments');
  String get replayVerbosityClearMistakes => _v('replayVerbosityClearMistakes');
  String get replayCardDeathWarnings => _v('replayCardDeathWarnings');
  String get replayOverrideNote => _v('replayOverrideNote');
  String get settingsReviewTitle => _v('settingsReviewTitle');
  String get settingsReviewSubtitle => _v('settingsReviewSubtitle');
  String get settingsReviewCardDeathWarningsDescription =>
      _v('settingsReviewCardDeathWarningsDescription');
  String get replayActionUnknown => _v('replayActionUnknown');

  /// Stands in for a card the reviewer could not have identified.
  ///
  /// Never "Joker": naming a specific card the player did not see is worse
  /// than admitting the card is unknown.
  String get replayUnnamedCard => _v('replayUnnamedCard');
  String get replayWinnerLabel => _v('replayWinnerLabel');

  // --- branch-and-play sandbox --------------------------------------------

  String get branchStart => _v('branchStart');
  String get branchUnavailableComplete => _v('branchUnavailableComplete');
  String get branchEntryTitle => _v('branchEntryTitle');
  String get branchEntryBody => _v('branchEntryBody');
  String get branchEntryBlind => _v('branchEntryBlind');
  String get branchEntryBlindNote => _v('branchEntryBlindNote');
  String get branchEntryStudy => _v('branchEntryStudy');
  String get branchEntryStudyNote => _v('branchEntryStudyNote');
  String get branchEntryCancel => _v('branchEntryCancel');
  String get branchSandboxBadge => _v('branchSandboxBadge');
  String get branchExitSandbox => _v('branchExitSandbox');
  String get branchExitTitle => _v('branchExitTitle');
  String get branchExitBody => _v('branchExitBody');
  String get branchExitConfirm => _v('branchExitConfirm');
  String get branchExitCancel => _v('branchExitCancel');
  String get branchPauseTitle => _v('branchPauseTitle');
  String get branchResume => _v('branchResume');
  String get branchRestart => _v('branchRestart');
  String get branchReturnToReplay => _v('branchReturnToReplay');
  String get branchCoachToggle => _v('branchCoachToggle');
  String get branchCompletionTitle => _v('branchCompletionTitle');
  String get branchCompletionBody => _v('branchCompletionBody');
  String get branchStudyHandClose => _v('branchStudyHandClose');

  /// Title of the read-only expanded view of one revealed hand.
  String branchStudyHandTitle(PlayerSeat seat) {
    final who = seatLabel(seat);
    return isRtl ? 'يد $who' : "$who's hand";
  }

  /// Semantics label for one opponent rail in study mode.
  String branchStudyHandExpand(PlayerSeat seat) {
    final who = seatLabel(seat);
    return isRtl ? 'اعرض يد $who' : "Show $who's hand";
  }

  // --- replay analysis coach ---------------------------------------------
  //
  // Whole sentences per case rather than glued fragments: Arabic and English
  // do not agree on where a seat name or a card goes, and a sentence assembled
  // from parts in the widget layer reads wrong in at least one of them.

  String replayPosition(int round, int step, int total) {
    return isRtl
        ? 'الجولة $round · $step من $total'
        : 'Round $round · $step of $total';
  }

  String replayRoundStart(int round) {
    return isRtl ? 'بداية الجولة $round' : 'Round $round begins';
  }

  /// Arabic verbs agree with their subject's gender, so an Arabic line reads
  /// "name: action" with the action as a noun.
  String replayActionLine(PlayerSeat seat, String phrase) {
    final who = seatLabel(seat);
    return isRtl ? '$who: $phrase' : '$who $phrase';
  }

  String replayActionDraw() =>
      isRtl ? 'سحب من المجموعة' : 'drew from the stock';

  String replayActionTakeDiscard(String card) {
    return isRtl ? 'أخذ $card من الكومة' : 'took the $card from the pile';
  }

  String replayActionUsePending(String card) {
    return isRtl ? 'استخدام $card المأخوذة' : 'used the taken $card';
  }

  String replayActionReturnPending() {
    return isRtl ? 'إعادة الورقة المأخوذة' : 'put the taken card back';
  }

  String replayActionReturnMelds() {
    return isRtl ? 'سحب تشكيلات الفتح' : 'took back the opening melds';
  }

  String replayActionReturnTablePlay() {
    return isRtl ? 'تراجع عن نقلة على الطاولة' : 'took back a table play';
  }

  String replayActionClaimFifty() {
    return isRtl ? 'مطالبة بالخمسين' : 'claimed Fifty';
  }

  String replayActionPlayMeld() {
    return isRtl ? 'إنزال تشكيلة' : 'laid down a meld';
  }

  String replayActionPlayMeldJoker() {
    return isRtl ? 'إنزال تشكيلة بجوكر' : 'laid down a meld using a joker';
  }

  String replayActionCover(String card) {
    return isRtl ? 'إضافة $card إلى تشكيلة' : 'laid the $card onto a meld';
  }

  String replayActionReplaceJoker(String card) {
    return isRtl ? 'استبدال جوكر بـ$card' : 'swapped the $card in for a joker';
  }

  String replayActionDiscard(String card) {
    return isRtl ? 'رمي $card' : 'discarded the $card';
  }

  String replayActionDiscardBlocked(String card) {
    return isRtl
        ? 'رمي $card رغم أنها تصلح للإضافة'
        : 'discarded the $card even though it fitted a meld';
  }

  String replayActionDiscardJoker(String card) {
    return isRtl ? 'رمي الجوكر $card' : 'discarded the joker $card';
  }

  String replayActionRoundReset({required bool passed}) {
    if (isRtl) {
      return passed
          ? 'طلب إعادة التوزيع، وتمت الموافقة'
          : 'طلب إعادة التوزيع، ورُفض الطلب';
    }
    return passed
        ? 'asked for a reset, and the table agreed'
        : 'asked for a reset, and the table refused';
  }

  // Insight sentences.

  String replayInsightDeadDevelopment(String cards) {
    return isRtl
        ? 'أنت متمسّك بـ$cards، وكل الأوراق التي تُكملها ظهرت بالفعل — لم تعد هذه المجموعة قابلة للاكتمال.'
        : 'You are holding $cards, and every card that would complete it has already appeared — that group can no longer become a meld.';
  }

  String replayInsightDeadPickup(String card) {
    return isRtl
        ? 'أخذتَ $card لتكمل مجموعة كل أوراقها المكمِّلة ظهرت بالفعل.'
        : 'You took the $card into a group whose completing cards have all already appeared.';
  }

  String replayInsightFeedRisk(String card, PlayerSeat target) {
    final who = seatLabel(target);
    return isRtl
        ? 'رميتَ $card، والدليل المعروض على الطاولة يشير إلى أنها قد تفيد $who.'
        : 'You passed the $card to $who, and what they have shown at the table suggests it may help them.';
  }

  String replayInsightSafeDiscard(String card, PlayerSeat target) {
    final who = seatLabel(target);
    return isRtl
        ? 'لا شيء مما ظهر على الطاولة يشير إلى أن $card تفيد $who.'
        : 'Nothing $who has shown suggests the $card helps them.';
  }

  String replayInsightMissedCover(String card) {
    return isRtl
        ? 'كانت $card تصلح للإضافة إلى تشكيلة على الطاولة في هذه النقلة.'
        : 'The $card could have gone onto a meld already on the table this turn.';
  }

  String replayInsightCollectingTell(PlayerSeat seat, String card) {
    final who = seatLabel(seat);
    return isRtl
        ? '$who: أخذ $card، وهذا يتّسق مع الأوراق المجموعة علنًا.'
        : '$who took the $card, which fits what they have been collecting in the open.';
  }

  String replayInsightOpponentOpened(PlayerSeat seat) {
    final who = seatLabel(seat);
    return isRtl ? 'هنا كان فتح $who.' : '$who opened here.';
  }

  String replayInsightFiftyWindow(String card, int seconds) {
    if (seconds == 1) {
      return isRtl
          ? 'كانت نافذة الخمسين مفتوحة على $card، وبقيت ثانية واحدة.'
          : 'A Fifty window was open on the $card, with 1 second left.';
    }
    return isRtl
        ? 'كانت نافذة الخمسين مفتوحة على $card، وبقي منها $seconds ثانية.'
        : 'A Fifty window was open on the $card, with $seconds seconds left.';
  }

  // Evidence lines.

  String replayEvidenceDeadIdentity(String card, int copies) {
    if (copies == 1) {
      return isRtl
          ? 'النسخة الوحيدة من $card مرئية بالفعل.'
          : 'The only copy of the $card is already visible.';
    }
    return isRtl
        ? 'كل نسخ $card ($copies) مرئية بالفعل.'
        : 'All $copies copies of the $card are already visible.';
  }

  String replayEvidencePickup(PlayerSeat seat, String cards) {
    final who = seatLabel(seat);
    return isRtl
        ? 'أوراق $who المأخوذة من الكومة: $cards.'
        : '$who took from the pile: $cards.';
  }

  String replayEvidenceVisibleMeld(String cards) {
    return isRtl
        ? 'مكشوف على الطاولة: $cards.'
        : 'Face up on the table: $cards.';
  }

  String replayEvidenceHandCount(PlayerSeat seat, int count) {
    final who = seatLabel(seat);
    if (count == 1) {
      return isRtl ? 'في يد $who ورقة واحدة.' : '$who is holding 1 card.';
    }
    return isRtl ? 'في يد $who $count ورقة.' : '$who is holding $count cards.';
  }

  String replayEvidenceOpeningState(PlayerSeat seat, int requirement) {
    final who = seatLabel(seat);
    return isRtl
        ? 'شرط الفتح لـ$who هو $requirement.'
        : 'The opening requirement for $who is $requirement.';
  }

  String replayEvidenceFiftyWindow(String card, int seconds) {
    if (seconds == 1) {
      return isRtl
          ? 'نافذة الخمسين على $card، بقيت ثانية واحدة.'
          : 'Fifty window on the $card, 1 second left.';
    }
    return isRtl
        ? 'نافذة الخمسين على $card، بقي $seconds ثانية.'
        : 'Fifty window on the $card, $seconds seconds left.';
  }

  String replayEvidenceScore(PlayerSeat seat, int score) {
    final who = seatLabel(seat);
    return isRtl ? 'نقاط $who: $score.' : "$who's score is $score.";
  }

  String replayEvidenceNoPublicTell(PlayerSeat seat, int meldCount) {
    final who = seatLabel(seat);
    return isRtl
        ? 'أوراق $who المأخوذة من الكومة لا تناسب هذه الورقة، ولا مكان لها في تشكيلات $who المكشوفة ($meldCount).'
        : '$who has taken nothing from the pile that this card fits, and none of their $meldCount face-up melds accepts it.';
  }

  String replayEvidenceOwnHand(String cards) {
    return isRtl ? 'في يدك: $cards.' : 'In your hand: $cards.';
  }

  String get historyCoachOn => _v('historyCoachOn');
  String get historyCoachOff => _v('historyCoachOff');
  String get historySetupHeading => _v('historySetupHeading');
  String get historyOutcomeHeading => _v('historyOutcomeHeading');
  String get historyWinnerLabel => _v('historyWinnerLabel');
  String get historyPlacementLabel => _v('historyPlacementLabel');

  String get statisticsTitle => _v('statisticsTitle');
  String get statisticsMenuLabel => _v('statisticsMenuLabel');
  String get statisticsEmptyTitle => _v('statisticsEmptyTitle');
  String get statisticsEmptyBody => _v('statisticsEmptyBody');
  String get statsOverallHeading => _v('statsOverallHeading');
  String get statsByDifficultyHeading => _v('statsByDifficultyHeading');
  String get statsByStrictnessHeading => _v('statsByStrictnessHeading');
  String get statsByCoachHeading => _v('statsByCoachHeading');
  String get statsCoachOnGroup => _v('statsCoachOnGroup');
  String get statsCoachOffGroup => _v('statsCoachOffGroup');
  String get statsGamesPlayed => _v('statsGamesPlayed');
  String get statsWinRate => _v('statsWinRate');
  String get statsAveragePlacement => _v('statsAveragePlacement');
  String get statsFiftyAttemptRate => _v('statsFiftyAttemptRate');
  String get statsFiftySuccessRate => _v('statsFiftySuccessRate');
  String get statsAverageMargin => _v('statsAverageMargin');
  String get statsMarginDirection => _v('statsMarginDirection');

  /// Note shown while the sample is too small to read much into.
  String statsLowDataNote(int matches) {
    return isRtl
        ? 'مبني على $matches مباريات فقط حتى الآن — الأرقام المبكرة تتقلب كثيراً.'
        : 'Based on just $matches so far — early numbers move a lot.';
  }

  /// Discloses the Fifty denominator when it is smaller than games played.
  ///
  /// Shown per slice, because a single difficulty or coaching group can hold
  /// unmeasured matches while the rest of the screen is fully measured.
  String statsFiftyMeasuredNote(int measured, int played) {
    return isRtl
        ? 'أرقام الخمسين محسوبة من $measured من أصل $played مباريات؛ الباقي لم يُقَس.'
        : 'Fifty figures from $measured of $played matches; the rest were never measured.';
  }

  /// One seat's final score, e.g. `You 4`.
  String historySeatScore(PlayerSeat seat, int score) {
    return '${seatLabel(seat)} $score';
  }

  /// The human seat's finishing position, e.g. `1st of 4`.
  String historyPlacementValue(int placement, int seats) {
    return isRtl ? 'المركز $placement من $seats' : '$placement of $seats';
  }

  /// Rounds dealt during a match.
  String historyRoundsValue(int rounds) {
    return isRtl ? '$rounds جولات' : '$rounds rounds';
  }

  /// Opening requirement shown on a history entry.
  String historyOpeningValue(int requirement) {
    return isRtl ? 'نزول $requirement' : '$requirement opening';
  }

  /// Joker count shown on a history entry.
  String historyJokersValue(int jokers) {
    return isRtl ? '$jokers جوكر' : '$jokers jokers';
  }

  /// Player-facing label for a [CpuDifficulty] profile.
  ///
  /// `CpuDifficulty.label` is an English-only constant, so it must never reach
  /// the UI.
  String cpuDifficultyLabel(CpuDifficulty difficulty) {
    return switch (difficulty) {
      CpuDifficulty.beginner => beginner,
      CpuDifficulty.casual => casual,
      CpuDifficulty.skilled => skilled,
      CpuDifficulty.expert => expert,
    };
  }

  /// Player-facing label for a [StarterMode].
  String starterModeLabel(StarterMode mode) {
    return switch (mode) {
      StarterMode.human => youStart,
      StarterMode.random => random,
    };
  }

  /// Player-facing label for a [TableStrictness] tier.
  String tableStrictnessLabel(TableStrictness tier) {
    if (isRtl) {
      return switch (tier) {
        TableStrictness.coaching => 'تدريب',
        TableStrictness.standard => 'قياسي',
        TableStrictness.strict => 'صارم',
        TableStrictness.table => 'طاولة',
      };
    }
    return switch (tier) {
      TableStrictness.coaching => 'Coaching',
      TableStrictness.standard => 'Standard',
      TableStrictness.strict => 'Strict',
      TableStrictness.table => 'Table',
    };
  }

  /// Player-facing description for a [TableStrictness] tier.
  String tableStrictnessDescription(TableStrictness tier) {
    if (isRtl) {
      return switch (tier) {
        TableStrictness.coaching =>
          'يمنع الحركات غير القانونية ويعرض تلميحات استباقية حسب الموقف.',
        TableStrictness.standard =>
          'يمنع الحركات غير القانونية، بدون تلميحات استباقية.',
        TableStrictness.strict => 'يسمح بأخطاء محددة مع +3، بدون تلميحات.',
        TableStrictness.table =>
          'يسمح بأخطاء مع +17 وإخراج اللاعب، بدون تلميحات.',
      };
    }
    return switch (tier) {
      TableStrictness.coaching =>
        'Blocks illegal moves and shows proactive contextual hints.',
      TableStrictness.standard => 'Blocks illegal moves, no proactive hints.',
      TableStrictness.strict =>
        'Allows selected mistakes with +3 penalty, no hints.',
      TableStrictness.table =>
        'Allows selected mistakes with +17 and round-out, no hints.',
    };
  }

  String cardThemePreview(String themeLabel) {
    return isRtl
        ? 'معاينة سمة أوراق $themeLabel'
        : '$themeLabel card theme preview';
  }

  String representedJoker(String represented) {
    return isRtl
        ? 'يمثل $represented في المجموعات والتكميلات والتسجيل.'
        : 'Represents $represented for melds, covers, and scoring.';
  }

  /// Button on a setup choice that opens its side-by-side guide.
  String get setupGuideButton => isRtl ? 'ما الفرق؟' : 'Compare';

  /// Marks the option currently chosen in a setup guide.
  String get setupGuideSelected => isRtl ? 'المختار' : 'Selected';

  String get cpuDifficultyGuideTitle =>
      isRtl ? 'مستويات المنافسين' : 'Opponent difficulty';

  String get cpuDifficultyGuideIntro => isRtl
      ? 'كل المنافسين يلعبون بالقوانين نفسها، ولا يرون إلا ما تراه أنت: الطاولة والرميات وعدد أوراق كل لاعب. ما يتغير هو ما ينتبهون له. اختر مستوى لتلعب ضده.'
      : 'Every opponent plays by the same rules and sees only what you see: '
            'the table, the discards, and how many cards each player holds. '
            'What changes is how much they notice. Tap a level to play '
            'against it.';

  /// One-line summary of a [CpuDifficulty], shown under the choice and in
  /// the guide.
  String cpuDifficultyTagline(CpuDifficulty difficulty) {
    if (isRtl) {
      return switch (difficulty) {
        CpuDifficulty.beginner => 'يتعلم اللعبة. يلعب أول حركة قانونية يراها.',
        CpuDifficulty.casual =>
          'لاعب مرتاح. يأخذ المجموعات الواضحة ونادرًا ما يقرأ يدك.',
        CpuDifficulty.skilled =>
          'لاعب متمكن. يتذكر الرميات الأخيرة ويتجنب تغذية خصومه.',
        CpuDifficulty.expert =>
          'لاعب حاد. يتذكر ما تأخذه من الرميات، ويحمي الجوكر، ويراهن على الخمسين.',
      };
    }
    return switch (difficulty) {
      CpuDifficulty.beginner =>
        'Learning the game. Plays the first legal move it sees.',
      CpuDifficulty.casual =>
        'A relaxed player. Takes the obvious melds, rarely reads you.',
      CpuDifficulty.skilled =>
        'A solid player. Remembers recent discards and avoids feeding you.',
      CpuDifficulty.expert =>
        'A sharp player. Remembers which discards you take, guards jokers, '
            'bets on Fifties.',
    };
  }

  /// What a [CpuDifficulty] actually does differently, for the guide.
  List<String> cpuDifficultyTraits(CpuDifficulty difficulty) {
    if (isRtl) {
      return switch (difficulty) {
        CpuDifficulty.beginner => const [
          'يسحب دائمًا من الكومة ولا يأخذ رميتك.',
          'يفوّت قرابة نصف فرص الخمسين.',
          'ينهي الجولة فور ما يستطيع.',
        ],
        CpuDifficulty.casual => const [
          'يأخذ رميتك إذا صنعت له مجموعة.',
          'يفوّت نحو ربع فرص الخمسين.',
          'يلاحظ أحيانًا الأوراق التي نفدت.',
        ],
        CpuDifficulty.skilled => const [
          'يتجنب رمي ما التقطه خصم للتو إن وجد ورقة أسلم.',
          'يفوّت فرصة خمسين واحدة من كل عشر.',
          'يزن انتظار الخمسين، بحذر أكثر من الخبير.',
        ],
        CpuDifficulty.expert => const [
          'يتجنب أن يرمي للاعب التالي ورقة كان يلتقطها، إن وجد ورقة أسلم.',
          'نادرًا ما يفوّت خمسين (3٪).',
          'يزن انتظار الخمسين حسب طبعه: بعضهم جريء وبعضهم حذر.',
        ],
      };
    }
    return switch (difficulty) {
      CpuDifficulty.beginner => const [
        'Always draws from the stock, never takes your discard.',
        'Misses almost half of its Fifty chances.',
        'Goes out the moment it can.',
      ],
      CpuDifficulty.casual => const [
        'Takes your discard when it makes a meld.',
        'Misses about a quarter of its Fifty chances.',
        'Sometimes notices which cards are dead.',
      ],
      CpuDifficulty.skilled => const [
        'Avoids throwing what an opponent just picked up, when it has a safer card.',
        'Misses one Fifty chance in ten.',
        'Weighs holding out for a Fifty, more carefully than Expert.',
      ],
      CpuDifficulty.expert => const [
        'Avoids feeding the next player cards they have been picking up, when '
            'it has a safer card.',
        'Almost never misses a Fifty (3%).',
        'Weighs holding out for a Fifty by temperament: some opponents are '
            'daring, some cautious.',
      ],
    };
  }

  String get tableStrictnessGuideTitle =>
      isRtl ? 'صرامة الطاولة' : 'Table strictness';

  String get tableStrictnessGuideIntro => isRtl
      ? 'القوانين نفسها في كل مستوى. ما يتغير هو ماذا يحدث عند الخطأ. اختر مستوى لتلعب به.'
      : 'The rules are the same at every tier. What changes is what happens '
            'when someone makes a mistake. Tap a tier to play with it.';

  /// What a [TableStrictness] tier does with mistakes, hints and the Fifty
  /// button, for the guide.
  List<String> tableStrictnessTraits(TableStrictness tier) {
    if (isRtl) {
      return switch (tier) {
        TableStrictness.coaching => const [
          'الأخطاء: تُمنع قبل أن تحدث.',
          'التلميحات: المدرب يقترح حركتك ويشرح السبب.',
          'زر الخمسين: يظهر فقط حين تكون الخمسين حقيقية.',
        ],
        TableStrictness.standard => const [
          'الأخطاء: تُمنع قبل أن تحدث.',
          'التلميحات: لا شيء.',
          'زر الخمسين: يظهر فقط حين تكون الخمسين حقيقية.',
        ],
        TableStrictness.strict => const [
          'الأخطاء: تمر وتكلف +3، وتبقى في الجولة.',
          'التلميحات: لا شيء.',
          'زر الخمسين: يظهر في كل نافذة، والادعاء الخاطئ يكلف +3.',
        ],
        TableStrictness.table => const [
          'الأخطاء: تمر وتكلف +17، وتخرج من بقية الجولة.',
          'التلميحات: لا شيء.',
          'زر الخمسين: يظهر في كل نافذة، والادعاء الخاطئ يكلف +17.',
        ],
      };
    }
    return switch (tier) {
      TableStrictness.coaching => const [
        'Mistakes: blocked before they happen.',
        'Hints: the coach suggests your move and says why.',
        'Fifty button: shows only when a Fifty is real.',
      ],
      TableStrictness.standard => const [
        'Mistakes: blocked before they happen.',
        'Hints: none.',
        'Fifty button: shows only when a Fifty is real.',
      ],
      TableStrictness.strict => const [
        'Mistakes: allowed, and cost +3. You stay in the round.',
        'Hints: none.',
        'Fifty button: shows every window. A wrong claim costs +3.',
      ],
      TableStrictness.table => const [
        'Mistakes: allowed, cost +17, and you sit out the rest of the round.',
        'Hints: none.',
        'Fifty button: shows every window. A wrong claim costs +17.',
      ],
    };
  }

  String representedJokerGuided(String represented) {
    return isRtl
        ? 'يمثل $represented في المجموعات والتكميلات والتسجيل. عرض الذاكرة يكشفه لفترة قصيرة ثم يخفيه.'
        : 'Represents $represented for melds, covers, and scoring. Memory display reveals this briefly, then quiets it.';
  }

  String cardValue(int value) => isRtl ? 'القيمة $value.' : 'Value $value.';

  String cardValueGuided(int value) {
    return isRtl
        ? 'القيمة $value. يدخل في مجموعات الرتبة الواحدة أو سلاسل النوع الواحد عندما تكون قانونية.'
        : 'Value $value. Fits same-rank sets and same-suit runs when legal.';
  }

  String cardValueWithSuit(int value, String suit) {
    return isRtl ? 'القيمة $value. $suit.' : 'Value $value. $suit.';
  }

  // Round reset vote.
  String get roundResetOfferTitle => _v('roundResetOfferTitle');
  String get roundResetOfferBody => _v('roundResetOfferBody');
  String get roundResetAsk => _v('roundResetAsk');
  String get roundResetKeep => _v('roundResetKeep');
  String get roundResetYouAsked => _v('roundResetYouAsked');
  String get roundResetVoteBody => _v('roundResetVoteBody');
  String get roundResetAgree => _v('roundResetAgree');
  String get roundResetRefuse => _v('roundResetRefuse');
  String get roundResetPassed => _v('roundResetPassed');
  String get roundResetRefused => _v('roundResetRefused');

  String roundResetSeatAsked(PlayerSeat seat) => isRtl
      ? '${seatLabel(seat)}: طلب إعادة التوزيع'
      : '${seatLabel(seat)} asks for a reset';

  /// What a CPU says as it votes. Any [variant] picks one of the lines.
  ///
  /// Arabic lines avoid words that agree with the speaker's gender.
  String roundResetVoteLine({required bool agrees, required int variant}) {
    final lines = switch ((isRtl, agrees)) {
      (false, true) => const [
        'Fine by me.',
        'Yes, deal again.',
        'New cards? Sure.',
      ],
      (false, false) => const [
        'No, let\'s play.',
        'I\'ll keep mine.',
        'Not this time.',
      ],
      (true, true) => const [
        'لا مانع عندي.',
        'نعم، نوزّع من جديد.',
        'أوراق جديدة؟ تمام.',
      ],
      (true, false) => const ['لا، نلعب.', 'سأحتفظ بأوراقي.', 'ليس هذه المرة.'],
    };
    return lines[variant % lines.length];
  }

  /// How the player reads [seat]: "You", the opponent's name in this match,
  /// or "CPU North" where the match has no names (guided practice, and
  /// matches from before match seeds were kept).
  String seatLabel(PlayerSeat seat) {
    return opponentName(seat) ??
        switch (seat) {
          PlayerSeat.south => humanSeat,
          PlayerSeat.east => cpuEast,
          PlayerSeat.north => cpuNorth,
          PlayerSeat.west => cpuWest,
        };
  }

  /// The opponent's name on [seat], or null when that seat has none.
  String? opponentName(PlayerSeat seat) {
    final name = _opponents.nameFor(seat);
    return isRtl ? name?.arabic : name?.english;
  }

  /// [seatLabel] with the seat's place at the table, for screen readers: a
  /// name alone does not say where that player sits.
  String seatLabelWithPosition(PlayerSeat seat) {
    final name = opponentName(seat);
    if (name == null) {
      return seatLabel(seat);
    }
    final position = switch (seat) {
      PlayerSeat.south => isRtl ? 'جنوب' : 'South',
      PlayerSeat.east => isRtl ? 'شرق' : 'East',
      PlayerSeat.north => isRtl ? 'شمال' : 'North',
      PlayerSeat.west => isRtl ? 'غرب' : 'West',
    };
    return '$name ($position)';
  }

  String rankWord(CardRank rank) {
    if (isRtl) {
      return switch (rank) {
        CardRank.ace => 'آس',
        CardRank.two => 'اثنان',
        CardRank.three => 'ثلاثة',
        CardRank.four => 'أربعة',
        CardRank.five => 'خمسة',
        CardRank.six => 'ستة',
        CardRank.seven => 'سبعة',
        CardRank.eight => 'ثمانية',
        CardRank.nine => 'تسعة',
        CardRank.ten => 'عشرة',
        CardRank.jack => 'ولد',
        CardRank.queen => 'ملكة',
        CardRank.king => 'ملك',
      };
    }
    return switch (rank) {
      CardRank.ace => 'Ace',
      CardRank.two => 'Two',
      CardRank.three => 'Three',
      CardRank.four => 'Four',
      CardRank.five => 'Five',
      CardRank.six => 'Six',
      CardRank.seven => 'Seven',
      CardRank.eight => 'Eight',
      CardRank.nine => 'Nine',
      CardRank.ten => 'Ten',
      CardRank.jack => 'Jack',
      CardRank.queen => 'Queen',
      CardRank.king => 'King',
    };
  }

  String suitWord(CardSuit suit) {
    if (isRtl) {
      return switch (suit) {
        CardSuit.spades => 'البستوني',
        CardSuit.hearts => 'القلوب',
        CardSuit.diamonds => 'الديناري',
        CardSuit.clubs => 'السباتي',
      };
    }
    return switch (suit) {
      CardSuit.spades => 'Spades',
      CardSuit.hearts => 'Hearts',
      CardSuit.diamonds => 'Diamonds',
      CardSuit.clubs => 'Clubs',
    };
  }

  String cardName(CardIdentity identity) {
    final rank = rankWord(identity.rank);
    final suit = suitWord(identity.suit);
    return isRtl ? '$rank من $suit' : '$rank of $suit';
  }

  String jokerAs(CardIdentity identity) {
    return isRtl
        ? 'جوكر كـ ${cardName(identity)}'
        : 'Joker as ${cardName(identity)}';
  }

  String jokerRepresenting(String represented) {
    return isRtl ? 'جوكر يمثل $represented' : 'Joker representing $represented';
  }

  String jokerDeclaredBySeat(PlayerSeat seat, CardIdentity identity) {
    final name = cardName(identity);
    return isRtl
        ? '${seatLabel(seat)}: إعلان الجوكر كـ $name.'
        : '${seatLabel(seat)} declared joker as $name.';
  }

  /// Note shown when a CPU seat picks up the top discard. [identity] is null
  /// for a joker.
  String seatTookDiscard(PlayerSeat seat, CardIdentity? identity) {
    final name = identity == null ? joker : cardName(identity);
    return isRtl
        ? '${seatLabel(seat)}: أخذ $name من الأرض.'
        : '${seatLabel(seat)} took the $name from the discard.';
  }

  String youDeclaredJoker(CardIdentity identity) {
    final name = cardName(identity);
    return isRtl ? 'أعلنت الجوكر كـ $name.' : 'You declared joker as $name.';
  }

  String playerFinished(PlayerSeat seat) {
    return isRtl
        ? 'إنهاء الجولة: ${seatLabel(seat)}'
        : '${seatLabel(seat)} finished';
  }

  String playerHitFifty(PlayerSeat seat) {
    return isRtl
        ? 'إعلان الخمسين: ${seatLabel(seat)}'
        : '${seatLabel(seat)} hit Fifty';
  }

  String roundToPlay(int roundNumber, PlayerSeat seat) {
    final seatName = seatLabel(seat);
    return isRtl
        ? 'الجولة $roundNumber، دور $seatName'
        : 'Round $roundNumber, '
              '${seat == PlayerSeat.south ? 'you' : seatName} to play';
  }

  /// Spoken summary of a seat plate: name, match score, cards in hand.
  String seatPlateSummary(String seatName, int? score, int cards) {
    if (isRtl) {
      final points = score == null ? '' : '، $score نقطة';
      return '$seatName$points، $cards ورقة';
    }
    final points = score == null ? '' : ', $score points';
    return '$seatName$points, $cards ${cards == 1 ? 'card' : 'cards'}';
  }

  /// Tooltip for a seat plate: name and match score.
  String seatPlateScore(String seatName, int score) =>
      isRtl ? '$seatName: $score نقطة' : '$seatName: $score points';

  /// Row label for a round in the score book (`R3`).
  String scoreBookRound(int roundNumber) =>
      isRtl ? 'ج$roundNumber' : 'R$roundNumber';

  /// Row label for the round in play.
  String get scoreBookNow => isRtl ? 'الآن' : 'Now';

  /// Legend naming the elimination score.
  String scoreBookOutAt(int limit) =>
      isRtl ? 'الخروج عند $limit' : 'Out at $limit';

  /// Accessible description of one score book cell.
  String scoreBookCell(String seatName, int total, int delta) => isRtl
      ? '$seatName: $total، ${delta >= 0 ? '+' : ''}$delta في الجولة'
      : '$seatName: $total, ${delta >= 0 ? '+' : ''}$delta this round';

  String startedBy(String starterLabel) {
    return isRtl ? 'البداية: $starterLabel' : 'Started by $starterLabel';
  }

  String onTheTable(String currentLabel) {
    return isRtl ? 'على الطاولة: $currentLabel' : 'On the table: $currentLabel';
  }

  String cardsCountTag(int cards) => isRtl ? '$cards أوراق' : 'cards $cards';

  String nextRoundStartsWith(PlayerSeat seat) {
    return isRtl
        ? 'الجولة التالية تبدأ مع ${seatLabel(seat)}.'
        : 'Next round starts with ${seatLabel(seat)}.';
  }

  String playerWinsMatch(PlayerSeat seat) {
    return isRtl
        ? 'الفائز بالمباراة: ${seatLabel(seat)}.'
        : '${seatLabel(seat)} wins the match.';
  }

  String matchWinnerHeadline(PlayerSeat seat) {
    if (seat == PlayerSeat.south) {
      return youWinTheMatch;
    }
    return isRtl
        ? 'الفائز بالمباراة: ${seatLabel(seat)}'
        : '${seatLabel(seat)} wins the match';
  }

  String eliminatedInRound(int round) {
    return isRtl ? 'الخروج في الجولة $round' : 'Eliminated in round $round';
  }

  /// Heading of the end-of-match round-by-round table.
  String get roundByRound => isRtl ? 'جولة بجولة' : 'Round by round';

  /// Round column header and round labels in the breakdown.
  String roundShort(int round) => isRtl ? 'ج$round' : 'R$round';

  /// Totals row of the breakdown.
  String get matchTotal => isRtl ? 'المجموع' : 'Total';

  /// Marker for a drawn round in the breakdown.
  String get roundDrawShort => isRtl ? 'تعادل' : 'Draw';

  /// Note when a resumed older save carries no records for its first rounds.
  String earlierRoundsNotRecorded(int firstRecorded) => isRtl
      ? 'الجولات قبل الجولة $firstRecorded لم تُسجَّل.'
      : 'Rounds before round $firstRecorded were not recorded.';

  String roundsPlayed(int rounds) {
    if (isRtl) {
      return rounds == 1 ? 'لُعبت جولة واحدة' : 'لُعبت $rounds جولات';
    }
    return rounds == 1 ? '1 round played' : '$rounds rounds played';
  }

  String cpuTurnSafetyCapReached(int limit, PlayerSeat seat) {
    return isRtl
        ? 'توقف دور الكمبيوتر بعد $limit حركة عند ${seatLabel(seat)}.'
        : 'CPU turn safety cap $limit reached at ${seatLabel(seat)}.';
  }

  String cpuTurnPaused(PlayerSeat seat) {
    return isRtl
        ? 'توقف دور الكمبيوتر عند ${seatLabel(seat)}.'
        : 'CPU turn paused at ${seatLabel(seat)}.';
  }

  String roundResultDetailNormal() {
    return isRtl
        ? 'أضيفت الأوراق المتبقية. الفائز يأخذ -1.'
        : 'Remaining cards were added. Winner receives -1.';
  }

  String roundResultDetailFifty({required bool firstRoundException}) {
    if (isRtl) {
      return firstRoundException
          ? 'خمسين الجولة الأولى: الفائز يأخذ -1؛ الرامي يأخذ الأوراق زائد 3.'
          : 'الخمسين: الفائز يأخذ -3؛ الرامي يأخذ الأوراق زائد 3.';
    }
    return firstRoundException
        ? 'First-round Fifty: winner receives -1; discarder takes cards plus 3.'
        : 'Fifty: winner receives -3; discarder takes cards plus 3.';
  }

  String roundResultDetailDraw() {
    return isRtl
        ? 'نفدت كومة السحب. لا توجد تغييرات في النقاط.'
        : 'Stock exhausted. No score changes.';
  }

  String gameMessage(String message) {
    if (!isRtl) {
      return message;
    }

    final openingBelow = RegExp(
      r'^Opening value (\d+) is below (\d+)\.$',
    ).firstMatch(message);
    if (openingBelow != null) {
      return 'قيمة الافتتاح ${openingBelow.group(1)} أقل من ${openingBelow.group(2)}.';
    }

    final openingSufficient = RegExp(
      r'^Opening value (\d+) is sufficient\.$',
    ).firstMatch(message);
    if (openingSufficient != null) {
      return 'قيمة الافتتاح ${openingSufficient.group(1)} كافية.';
    }

    final jokerAsMatch = RegExp(r'^(.+) Joker as (.+)\.$').firstMatch(message);
    if (jokerAsMatch != null) {
      return '${gameMessage(jokerAsMatch.group(1)!.trim())} جوكر كـ ${jokerAsMatch.group(2)}.';
    }

    return switch (message) {
      'That card cannot be discarded now.' => 'لا يمكن رمي هذه الورقة الآن.',
      'Drop a valid meld, cover, or joker replacement.' =>
        'أسقط مجموعة صحيحة أو تكملة أو استبدال جوكر.',
      'That card does not fit this meld.' =>
        'هذه الورقة لا تناسب هذه المجموعة.',
      'Could not save the table. You can keep playing.' =>
        'تعذر حفظ الطاولة. يمكنك متابعة اللعب.',
      'Only the immediate next player can claim Fifty.' =>
        'اللاعب التالي مباشرة فقط يمكنه إعلان الخمسين.',
      'Fifty timer expired.' => 'انتهى مؤقت الخمسين.',
      'Fifty must use the discarded card in the finish.' =>
        'يجب أن يستخدم الخمسين الورقة المرمية في الإنهاء.',
      'Valid Fifty.' => 'خمسين صحيح.',
      'Fifty claimed.' => 'أُعلن الخمسين.',
      'Fifty claimed — prove the finish before ending the turn.' =>
        'أُعلن الخمسين — أثبت الإنهاء قبل نهاية الدور.',
      'Fifty proven.' => 'أُثبت الخمسين.',
      'The claimed card must be used in a meld or cover, never discarded.' =>
        'الورقة المعلنة يجب أن تُستخدم في مجموعة أو تكميلة، ولا تُرمى أبدا.',
      'That last card does not prove the Fifty.' =>
        'هذه الورقة الأخيرة لا تثبت الخمسين.',
      'That card cannot end the proof turn — pick a plain discard.' =>
        'هذه الورقة لا تنهي دور الإثبات — اختر رمية عادية.',
      'Prove the Fifty before ending the turn.' =>
        'أثبت الخمسين قبل إنهاء الدور.',
      'The claimed card cannot be returned — prove the Fifty or end the '
          'turn.' =>
        'لا يمكن إرجاع الورقة المعلنة — أثبت الخمسين أو أنهِ الدور.',
      'The taken card cannot be discarded — use it in a meld or cover.' =>
        'لا يمكن رمي الورقة المأخوذة — استخدمها في مجموعة أو تكميلة.',
      'Use or return the taken card before ending the turn.' =>
        'استخدم الورقة المأخوذة أو أرجعها قبل إنهاء الدور.',
      'Take back your staged melds before returning the taken card.' =>
        'استرجع مجموعاتك المرحلية قبل إرجاع الورقة المأخوذة.',
      'Final discard may use a cover.' => 'يمكن أن تكون الرمية الأخيرة تكملة.',
      'This card is a cover and cannot be discarded normally.' =>
        'هذه الورقة تكملة ولا يمكن رميها بشكل عادي.',
      'Card can be discarded.' => 'يمكن رمي الورقة.',
      'A finish needs exactly one final discard.' =>
        'الإنهاء يحتاج رمية أخيرة واحدة بالضبط.',
      'A finish needs played cards before the final discard.' =>
        'الإنهاء يحتاج أوراقا ملعوبة قبل الرمية الأخيرة.',
      'Unopened players must open or finish a perfect hand.' =>
        'اللاعب الذي لم يفتح يجب أن يفتح أو ينهي يدا كاملة.',
      'Perfect hand finish bypasses opening.' =>
        'إنهاء اليد الكاملة يتجاوز الافتتاح.',
      'Valid finish.' => 'إنهاء صحيح.',
      'Stock still has cards.' => 'ما زالت كومة السحب تحتوي أوراقا.',
      'Only an immediate finish may continue after empty stock.' =>
        'بعد نفاد السحب، لا يستمر اللعب إلا بإنهاء مباشر.',
      'Stock is empty; round ends as a draw.' =>
        'كومة السحب فارغة؛ تنتهي الجولة بالتعادل.',
      'Valid set.' => 'مجموعة صحيحة.',
      'Valid low-ace sequence.' => 'سلسلة آس منخفض صحيحة.',
      'Valid high-ace sequence.' => 'سلسلة آس مرتفع صحيحة.',
      'Jokers cannot be discarded during normal play.' =>
        'لا يمكن رمي الجوكر أثناء اللعب العادي.',
      'This strictness blocks that illegal action.' =>
        'مستوى الصرامة هذا يمنع هذه الحركة غير القانونية.',
      'Strict penalty: +3.' => 'عقوبة الوضع الصارم: +3.',
      'Table mistake: +17 and out of this round.' =>
        'خطأ وضع الطاولة: +17 وخروج من هذه الجولة.',
      'This player has already opened.' => 'هذا اللاعب فتح بالفعل.',
      'Covers cannot satisfy opening.' => 'التكميلات لا تحقق الافتتاح.',
      'Opening needs at least one meld.' =>
        'الافتتاح يحتاج مجموعة واحدة على الأقل.',
      'Table plays returned to your hand.' => 'أعيدت لعبات الطاولة إلى يدك.',
      'Covers returned to your hand.' => 'أعيدت التكميلات إلى يدك.',
      'Opening melds returned to your hand.' =>
        'أعيدت مجموعات الافتتاح إلى يدك.',
      'Valid table play.' => 'لعب طاولة صحيح.',
      _ => message,
    };
  }
}

/// Makes the current localized string catalog available to descendants.
class AppStringsScope extends InheritedWidget {
  /// Creates a string scope.
  const AppStringsScope({
    super.key,
    required this.strings,
    required super.child,
  });

  /// Active localized strings.
  final AppStrings strings;

  /// Reads the nearest string scope, falling back to English.
  static AppStrings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.strings ?? AppStrings.english;
  }

  @override
  bool updateShouldNotify(covariant AppStringsScope oldWidget) {
    return oldWidget.strings != strings;
  }
}

/// Convenience access for localized strings in widgets.
extension AppStringsBuildContext on BuildContext {
  /// Active string catalog.
  AppStrings get strings => AppStrings.of(this);
}

const _englishValues = {
  'appTitle': 'Hareeg Table',
  'homeTitle': 'Hareeg Table',
  'newGame': 'New Game',
  'continueGame': 'Continue',
  'settings': 'Settings',
  'rulesHelp': 'Rules / Help',
  'noSavedMatch': 'No saved match yet',
  'checkingSavedMatch': 'Checking saved match...',
  'abandonSavedMatch': 'Abandon saved match',
  'classicModeDescription':
      'Four seats, anti-clockwise turns, 51 opening, covers, jokers, and Fifty.',
  'setupTitle': 'Classic Hareeg setup',
  'startTable': 'Start Table',
  'couldNotSaveSetup':
      'Could not save game setup. You can still start with your selected settings.',
  'humanSeat': 'You',
  'stock': 'Stock',
  'discard': 'Discard',
  'drawStock': 'Draw Stock',
  'takeBackMelds': 'Take Back Melds',
  'undoTablePlays': 'Undo',
  'settingsTitle': 'Settings',
  'helpTitle': 'Classic Hareeg rules',
  'helpIntro':
      'A quick table reference for Classic Hareeg rules, scoring, Fifty, and resume behavior.',
  'helpSetupTitle': 'Setup',
  'helpSetupBody':
      'Classic Hareeg uses four seats, one human player, three CPU players, and anti-clockwise turns. The app defaults to two decks and two jokers so there are enough cards for a four-seat deal. The starter receives 15 cards and skips the first draw.',
  'helpTurnFlowTitle': 'Turn flow',
  'helpTurnFlowBody':
      'The starter begins in action phase. Other turns begin by drawing from stock or taking the previous discard. A taken discard becomes pending: it may be used in a meld or cover at any point of the turn, but the turn cannot end while it sits unused and it can never be the turn\'s closing discard. Until it is used, it may be returned instead.',
  'helpRoundResetTitle': 'Round reset',
  'helpRoundResetBody':
      'Before anyone plays, a player holding four pairs of identical cards, or three pairs and a joker, can ask for a new deal. Every other player votes, and it passes when at least half agree. Scores, round and starter stay the same. If it is refused, that player cannot ask again this round.',
  'helpOpeningTitle': 'Opening and benchmark',
  'helpOpeningBody':
      'The default opening requirement is 51, with 75 available as a setup option. A player opens by placing one or more new melds whose combined value reaches the current requirement. Covers do not count toward opening. The first opener owns the benchmark and can raise it until a second player opens, then the benchmark locks.',
  'helpCoversTitle': 'Covers',
  'helpCoversBody':
      'A cover is a card that can extend an existing table meld right now. Sequence covers are direct neighbors only; after a card is placed, chained covers may become legal. Covers cannot normally be discarded by opened or unopened players, but a cover may be the final discard when finishing.',
  'helpJokersTitle': 'Jokers',
  'helpJokersBody':
      'Jokers represent a chosen card identity when placed in a meld or cover. If several identities are legal, the human player must choose; CPU players choose deterministically. Opened players may replace a table joker with the represented card and take the joker. Normal joker discard is always blocked, but a joker may be the final discard.',
  'helpFiftyTitle': 'Fifty / Khamsin',
  'helpFiftyBody':
      'After a discard, only the immediate next player can claim Fifty, and only before the timer expires. Claiming takes the thrown card into the hand; the claimant then proves the finish with no timer — melds, covers, or chained covers in any order — and the claimed card must end up in a meld or cover, never as the discard. Coaching and Standard show the Fifty action only when the finish is provable and block ending the turn unproven; on Strict an unproven exit charges +3 and the turn ends normally, on Table it removes the claimant from the round. If the timer is missed, the player may still take the discard normally when legal, but the finish scores as normal instead of Fifty.',
  'helpScoringTitle': 'Scoring',
  'helpScoringBody':
      'Normal winners score -1. In Fifty, the winner scores -3, except the first dealt round uses -1, and the discarder adds remaining cards plus 3. Other active players add remaining card count. Drawn rounds do not change scores. Players at 31 or more are eliminated, and the last remaining player wins.',
  'helpMistakePresetsTitle': 'Mistake handling',
  'helpMistakePresetsBody':
      'Coaching and Standard block illegal actions. Strict allows selected mistakes with +3 and keeps the player in the round. Table allows selected mistakes with +17 and removes that player from the current round. Normal joker discard stays blocked at every strictness.',
  'helpPauseResumeTitle': 'Pause and resume',
  'helpPauseResumeBody':
      'The app saves active Classic Hareeg table state locally at safe table changes. Continue resumes the saved hands, stock, discard pile, turn phase, pending discard, and setup. Abandon saved match clears the local save.',
  'helpPlannedModesTitle': 'Planned modes',
  'helpPlannedModesBody':
      'Hareeg 14 and a dedicated Fifties mode are planned future modes. The first release focuses on Classic Hareeg.',
  'splashTagline': 'Offline Classic Hareeg',
  'splashTapToContinue': 'Tap to continue',
  'scores': 'Scores',
  'pauseTable': 'Pause',
  'skipToNextRound': 'Skip to next round',
  'scoresTitle': 'Match scores',
  'pauseTitle': 'Paused',
  'resumeTable': 'Resume table',
  'leaveTable': 'Leave table',
  'pauseInMatchControls': 'In-match settings',
  'motionSpeedLabel': 'Motion speed',
  'fastCpuTurns': 'Fast CPU turns',
  'fastCpuTurnsDescription':
      'Shorten CPU pauses and card flights so opponent turns resolve faster.',
  'hapticsLabel': 'Table haptics',
  'hapticsHelp': 'Light vibrations on taps, drops, and Fifty.',
  'soundLabel': 'Table sounds',
  'soundHelp': 'Play card movement and table feedback sounds.',
  'highContrastCards': 'High-contrast cues',
  'highContrastCardsDescription':
      'Strengthen card highlights and table pop-ups without changing the selected deck art.',
  'aboutLicenses': 'About & Licenses',
  'aboutHeader': 'Hareeg Table',
  'aboutBody':
      'Open-source Sudanese Hareeg, offline-first, ad-free. Source on GitHub.',
  'whyThisExistsHeader': 'Why this exists',
  'whyThisExistsBody':
      'I built Hareeg Table because I got tired of a Hareeg app that didn\'t '
      'respect the person playing it.\n\n'
      'It had ads. I put up with them. Then one match, while I was offline, it '
      'threw a blank white box onto the screen and made me sit there waiting to '
      '"watch" an ad that was never going to load. No internet, no ad, nothing '
      'actually there. It paused my game to show me a void, and they didn\'t '
      'even get paid for the interruption.\n\n'
      'That was the moment. If an app will break a game you\'re enjoying to show '
      'a loading screen for nothing, the bar is on the floor. So I wrote my own.'
      '\n\n'
      'Hareeg Table is offline-first and ad-free. It doesn\'t interrupt your '
      'hand to entertain itself. The only thing it ever sends is a bug report, '
      'and only if you tap the button or hit a crash. Never your name, never '
      'your data, never mid-game.',
  'licensesThemesHeader': 'Card themes',
  'licensesSoundsHeader': 'Sound effects',
  'kenneyCasinoAudio': 'Kenney Casino Audio',
  'kenneyCasinoAudioAttribution':
      'Kenney.nl Casino Audio, Creative Commons CC0 1.0 Universal.',
  'kenneyCasinoAudioUrl': 'https://kenney.nl/assets/casino-audio',
  'licensesFontsHeader': 'Typefaces',
  'fontReemKufiAttribution':
      'Reem Kufi by Khaled Hosny and Santiago Orozco, SIL Open Font License 1.1.',
  'fontPlexArabicAttribution':
      'IBM Plex Sans Arabic by IBM, SIL Open Font License 1.1.',
  'licensesFooter':
      'Bundled assets keep their original CC0 / Public Domain licenses.',
  'playMeld': 'Play meld',
  'sortByRank': 'Rank',
  'sortBySuit': 'Suit',
  'sortManual': 'Manual',
  'sortByRankDescription': 'Rank-major, then suit.',
  'sortBySuitDescription': 'Suit-major, then rank.',
  'sortManualDescription': 'Drag to reorder cards yourself.',
  'tableRules': 'Table rules',
  'tableRulesDescription': 'Deck count and fifty-claim window.',
  'deckCount': 'Deck count',
  'fiftyTimer': 'Fifty timer',
  'fiftyLapsedFinishOnly':
      'Fifty window closed. Stock is empty: take the discard only to finish, or return it to end the round.',
  'handSort': 'Card sorting',
  'handSortDescription': 'Initial sort applied to your hand each round.',
  'tableStrictnessTitle': 'Table strictness',
  'tableStrictnessSectionDescription':
      'Rule enforcement, hints, and joker memory behavior. Locked during an active match.',
  'strictnessLockedActiveMatch':
      'Strictness is locked during an active match. Leave the table and start a new game to change it.',
  'look': 'Look',
  'lookDescription': 'Card faces and the felt under them.',
  'feel': 'Feel',
  'feelDescription': 'Motion, haptics, sound.',
  'language': 'Language',
  'languageDescription': 'Choose the table language.',
  'englishLanguage': 'English',
  'arabicLanguage': 'Arabic',
  'tableSurface': 'Table surface',
  'tableSurfaceDescription':
      'Tap a swatch to switch the material under the cards and meld zones. Rules and card art stay unchanged.',
  'themeLockedActiveMatch': 'Theme picker is locked during an active match.',
  'codeRendered': 'Code-rendered',
  'bundledAsset': 'Bundled asset',
  'smallTableReady': 'Small-table ready',
  'compactQaPending': 'Compact QA pending',
  'cpuDifficulty': 'CPU difficulty',
  'beginner': 'Beginner',
  'casual': 'Casual',
  'skilled': 'Skilled',
  'expert': 'Expert',
  'firstStarter': 'First starter',
  'youStart': 'You start',
  'random': 'Random',
  'openingRequirement': 'Opening requirement',
  'jokers': 'Jokers',
  'historyTitle': 'Match history',
  'historyMenuLabel': 'History',
  'historyEmptyTitle': 'No saved matches yet',
  'historyEmptyBody':
      'Play a match through to a winner and it will be saved here, with the '
      'setup it was played under and how it finished.',
  'historyLoadFailedRetryableTitle': 'Could not open your history',
  'historyLoadFailedRetryableBody':
      'Your saved matches could not be read just now. They are still there — '
      'try again.',
  'historyLoadFailedCorruptTitle': 'Your saved history cannot be read',
  'historyLoadFailedCorruptBody':
      'The stored history data is damaged, so it cannot be opened. Trying '
      'again will not change that.',
  'historyRetry': 'Try again',
  'historyCancel': 'Cancel',
  'historyDelete': 'Delete',
  'historyDeleteTooltip': 'Delete this match',
  'historyDeleteConfirmTitle': 'Delete this match?',
  'historyDeleteConfirmBody':
      'Its summary and its replay will both be removed. This cannot be undone.',
  'historyDeleteFailedRetryable':
      'That match could not be deleted just now. It is still here — try again.',
  'historyDeleteFailedCorrupt':
      'Your saved history cannot be read, so that match cannot be removed. '
      'Trying again will not change that.',
  'historyReplayAvailable': 'Replay saved',
  'historyReplayUnavailable': 'Replay unavailable',
  'replayTitle': 'Replay',
  'replayBack': 'Back',
  'replayLoading': 'Rebuilding the match…',
  'replayFirst': 'Jump to the start',
  'replayPrevious': 'Previous step',
  'replayNext': 'Next step',
  'replayLast': 'Jump to the end',
  'replayPreviousRound': 'Previous round',
  'replayNextRound': 'Next round',
  'replaySeek': 'Scrub through the match',
  'replayDeal': 'The hand is dealt',
  'replayRetry': 'Try again',
  'replayUnavailableTitle': 'This replay cannot be opened',
  'replayReasonDataUnusable':
      'The saved replay for this match is missing or unreadable. The match summary is kept, but it can no longer be replayed.',
  'replayReasonReconstructionFailed':
      'The saved replay could not be rebuilt into a playable match. The match summary is kept, but it can no longer be replayed.',
  'replayReasonMetadataInvalid':
      'The saved replay does not match the game it describes, so replaying it would show the wrong thing. The match summary is kept, but it can no longer be replayed.',
  'replayLoadFailedRetryable':
      'The replay could not be loaded just now. This usually passes.',
  'replayLoadFailedCorrupt':
      'Your match history could not be read. Reopening it will not help — the stored data itself is damaged.',
  'replayCoachTitle': 'Analysis',
  'replayCoachQuiet': 'Nothing worth flagging on this move.',
  'replayCoachNothingToReview': 'Step to a played move to see the analysis.',
  'replayVerbosityNarrateAll': 'Narrate everything',
  'replayVerbosityLabel': 'Explanation detail',
  'replayVerbosityKeyMoments': 'Key moments',
  'replayVerbosityClearMistakes': 'Clear mistakes only',
  'replayCardDeathWarnings': 'Dead-card warnings',
  'replayOverrideNote': 'Changed for this replay only.',
  'settingsReviewTitle': 'Review & analysis',
  'settingsReviewSubtitle':
      'How much the analysis coach says while you replay a finished match.',
  'settingsReviewCardDeathWarningsDescription':
      'Warn when all copies of a needed card are already visible.',
  'replayActionUnknown': 'made a move',
  'replayUnnamedCard': 'a card',
  'replayWinnerLabel': 'Winner',
  'branchStart': 'Play on from here',
  'branchUnavailableComplete':
      'The match is already decided at this step, so there is nothing left to '
      'play out.',
  'branchEntryTitle': 'Play on from here',
  'branchEntryBody':
      'Take the south seat from this exact position and play it out against '
      'live opponents. Nothing you do here is saved, and your history and '
      'statistics stay exactly as they are.',
  'branchEntryBlind': 'Play blind',
  'branchEntryBlindNote':
      'Opponent hands stay hidden, exactly as they were in the real match.',
  'branchEntryStudy': 'Study mode',
  'branchEntryStudyNote':
      'Every opponent hand is face up. Seeing them changes nothing about how '
      'they play.',
  'branchEntryCancel': 'Not now',
  'branchSandboxBadge': 'Sandbox',
  'branchExitSandbox': 'Leave the sandbox',
  'branchExitTitle': 'Leave this sandbox?',
  'branchExitBody':
      'You have played on from the branch point. Leaving discards everything '
      'that happened here and returns you to the replay.',
  'branchExitConfirm': 'Discard and return',
  'branchExitCancel': 'Keep playing',
  'branchPauseTitle': 'Sandbox paused',
  'branchResume': 'Resume',
  'branchRestart': 'Restart from branch point',
  'branchReturnToReplay': 'Return to replay',
  'branchCoachToggle': 'Live coach',
  'branchCompletionTitle': 'Sandbox finished',
  'branchCompletionBody':
      'This was an experiment: nothing was saved, and your history and '
      'statistics are unchanged.',
  'branchStudyHandClose': 'Close',
  'historyCoachOn': 'Coach was on',
  'historyCoachOff': 'No coach',
  'historySetupHeading': 'Setup',
  'historyOutcomeHeading': 'Result',
  'historyWinnerLabel': 'Winner',
  'historyPlacementLabel': 'Your place',
  'statisticsTitle': 'Statistics',
  'statisticsMenuLabel': 'Stats',
  'statisticsEmptyTitle': 'No statistics yet',
  'statisticsEmptyBody':
      'Finish a match and your numbers start here — win rate, placement, '
      'Fifty rates, and scoring margin.',
  'statsOverallHeading': 'Overall',
  'statsByDifficultyHeading': 'By CPU difficulty',
  'statsByStrictnessHeading': 'By table strictness',
  'statsByCoachHeading': 'By coaching',
  'statsCoachOnGroup': 'Coach on',
  'statsCoachOffGroup': 'Coach off',
  'statsGamesPlayed': 'Games played',
  'statsWinRate': 'Win rate',
  'statsAveragePlacement': 'Average place',
  'statsFiftyAttemptRate': 'Fifty attempt rate',
  'statsFiftySuccessRate': 'Fifty success rate',
  'statsAverageMargin': 'Average margin',
  'statsMarginDirection':
      'Positive means you finished ahead of your best '
      'opponent.',
  'houseRules': 'House rules',
  'edit': 'Edit',
  'normal': 'Normal',
  'fast': 'Fast',
  'reduced': 'Reduced',
  'normalMotion': 'Normal motion',
  'fastMotion': 'Fast motion',
  'reducedMotion': 'Reduced motion',
  'normalMotionHint': 'Cards travel across the table at an easy pace.',
  'fastMotionHint': 'Quicker card moves and shorter pauses between turns.',
  'reducedMotionHint':
      'Cards fade in where they land instead of travelling. Pauses stay normal.',
  'osReducedMotionHint':
      'Your device asks for less motion, so cards fade in where they land '
      'whatever you pick here.',
  'sandlineLounge': 'Sandline Lounge',
  'darkFelt': 'Dark felt',
  'lightWood': 'Light wood',
  'midnightSapphire': 'Midnight sapphire',
  'crimsonClay': 'Crimson clay',
  'close': 'Close',
  'empty': 'Empty',
  'matchOver': 'Match over',
  'youWinTheMatch': 'You win the match',
  'newMatchSameSetup': 'New match, same setup',
  'wonByFifty': 'Won by Fifty',
  'wonByFinish': 'Won by finish',
  'returnToMenu': 'Return to menu',
  'leaveMatchTitle': 'Leave the table?',
  'leaveMatchBody':
      'Your match is saved — you can pick it up again from the menu.',
  'giveUpFiftyTitle': 'Give up the Fifty?',
  'giveUpFiftyBodyTable':
      'Put the picked-up card back to give up this Fifty. '
      'You\'ll take +17 and be out of this round.',
  'giveUpFiftyBodyPenalty':
      'Put the picked-up card back to give up this Fifty. '
      'You\'ll take the wrong-claim points penalty.',
  'giveUpFiftyConfirm': 'Give up',
  'keepTrying': 'Keep trying',
  'eliminated': 'Eliminated',
  'nextNow': 'Next now',
  'menu': 'Menu',
  'couldNotSaveTable': 'Could not save the table. You can keep playing.',
  'couldNotDiscardSave':
      'Could not confirm that the active save was discarded. Try again.',
  'archiveRecoveryRequired':
      'Your previous match has not been saved to History yet. Retry before starting a new match.',
  'archiveSaveFailed':
      'The match is over, but saving it to History failed. Retry before starting a rematch.',
  'discardDamagedSave': 'Discard damaged save?',
  'discardDamagedSaveWarning':
      'The active save cannot be read. Discarding it cannot be undone. Your saved History will not be deleted.',
  'historyPlacementUnknown': 'Placement unknown',
  'reportTableIssue': 'Report table issue',
  'exportMatchReport': 'Export match report',
  'matchReportShareReady': 'Match report ready to share.',
  'matchReportCopyFallback':
      'File sharing is not available here. Copy the report JSON instead?',
  'copyReport': 'Copy report',
  'matchReportCopied': 'Match report copied to clipboard.',
  'matchReportCopyFailed': 'Could not copy the match report.',
  'matchReportConfirmTitle': 'Report this table',
  'matchReportConfirmBody':
      'The report includes the current game state and diagnostics so this '
      'table can be reproduced. It does not include your name, settings, or '
      'any personal information.',
  'shareReport': 'Share report',
  'matchReportGenerationFailed': 'Could not generate the match report.',
  'cpuEast': 'CPU East',
  'cpuNorth': 'CPU North',
  'cpuWest': 'CPU West',
  'joker': 'Joker',
  'chooseJokerIdentity': 'Choose joker identity',
  'unassignedJoker': 'Unassigned joker.',
  'unassignedJokerGuided':
      'Unassigned joker. Pick its identity when a legal meld needs it.',
  'onboardingSkip': 'Skip intro',
  'onboardingNext': 'Next',
  'onboardingDone': 'Done',
  'onboardingStartPractice': 'Try guided practice',
  'onboardingStartPlaying': 'Start playing',
  'onboardingWelcomeTitle': 'Welcome to the table',
  'onboardingWelcomeBody':
      'Classic Hareeg is a four-seat card game played anti-clockwise. Build melds, open to the table requirement, and be the first to go out — the last player under 31 points wins the match.',
  'onboardingTurnTitle': 'A turn in three beats',
  'onboardingTurnBody':
      'Draw from stock or take the discard, play melds and covers when you can, then end your turn with a discard. Openings, covers, jokers, and Fifty add the pressure — each one has its own short practice hand.',
  'onboardingLearnTitle': 'Learn your way',
  'onboardingLearnBody':
      'Guided practice teaches one mechanic at a time in short, repeatable mini hands — separate from real matches. The live coach is different: it gives compact hints during real play on the Coaching table tier.',
  'onboardingReadyTitle': 'Ready when you are',
  'onboardingReadyBody':
      'Start with guided practice, or jump straight to a table. You can replay this intro any time from Rules / Help.',
  'practiceTitle': 'Guided practice',
  'practiceIntro':
      'Short mini hands, one mechanic each, ending the moment you show the move. Skip what you know, replay what you forget — this list never blocks normal play.',
  'practiceReplayIntro': 'Replay intro',
  'practiceStatusNotStarted': 'Not started',
  'practiceStatusSkipped': 'Skipped',
  'practiceStatusCompleted': 'Completed',
  'practiceStart': 'Start',
  'practiceReplay': 'Replay',
  'practiceSkip': 'Skip',
  'practiceUnskip': 'Unskip',
  'practiceComingSoon': 'This practice hand arrives in an upcoming update.',
  'practiceFollowStep': 'Good instinct — but follow the current step first.',
  'practiceNextLesson': 'Next lesson',
  'practicePackFundamentalsTitle': 'Fundamentals',
  'practicePackCoreTitle': 'Core turn basics',
  'practicePackTableTitle': 'Table mechanics',
  'practicePackFinishTitle': 'Finishing & Fifty',
  'practicePackTableStrictnessTitle': 'Table strictness',
  'practiceProgress': '{completed} of {total} completed',
  'practiceCardValuesTitle': 'What your cards are worth',
  'practiceCardValuesSummary':
      'Face cards and the ace are 10; number cards are their number.',
  'practiceMeldShapesTitle': 'Sets and runs',
  'practiceMeldShapesSummary':
      'The two meld shapes: same-rank sets and same-suit runs.',
  'practiceTheAceTitle': 'The Ace',
  'practiceTheAceSummary':
      'The ace runs high or low — and a low run that reaches a five flips '
      'it to 1.',
  'practiceTurnRhythmTitle': 'Turn rhythm',
  'practiceTurnRhythmSummary':
      'Draw, play if you can, then discard to end your turn.',
  'practiceFirstMeldTitle': 'Your first meld',
  'practiceFirstMeldSummary':
      'Open the table with one run straight from your own hand.',
  'practiceDiscardOpeningTitle': 'Opening from the discard',
  'practiceDiscardOpeningSummary':
      'Take the thrown card that pushes your opening past 51.',
  'practiceBaitDiscardTitle': 'The bait discard',
  'practiceBaitDiscardSummary':
      'A useful-looking discard is not always worth taking.',
  'practicePendingDiscardTitle': 'Taking the discard',
  'practicePendingDiscardSummary':
      'A taken discard must be used in a play or returned before drawing.',
  'practiceOpeningTitle': 'Opening to 51',
  'practiceOpeningSummary':
      'Stage melds worth the opening requirement in one turn.',
  'practiceBenchmarkTitle': 'Benchmark pressure',
  'practiceBenchmarkSummary':
      'A high first opening raises what everyone else must reach.',
  'practiceSequenceCoverTitle': 'Stacking covers',
  'practiceSequenceCoverSummary':
      'Grow a run by two and fill a second meld in the same turn.',
  'practiceSetCoverTitle': 'Your first cover',
  'practiceSetCoverSummary':
      'Extend another player\'s meld with one card of your own.',
  'practiceCoverDiscardTitle': 'Cover discard rules',
  'practiceCoverDiscardSummary':
      'Why a playable cover usually cannot be thrown away.',
  'practiceJokerIdentityTitle': 'Joker identity',
  'practiceJokerIdentitySummary':
      'Choose exactly what a placed joker represents.',
  'practiceJokerReplacementTitle': 'Joker replacement',
  'practiceJokerReplacementSummary':
      'Swap in the real card to reclaim a joker from the table.',
  'practiceFinalDiscardTitle': 'The final discard',
  'practiceFinalDiscardSummary':
      'Finishing always keeps one last card to throw.',
  'practiceNormalFinishTitle': 'Finishing a round',
  'practiceNormalFinishSummary':
      'Go out cleanly and see how the round is scored.',
  'practicePerfectHandTitle': 'The perfect hand',
  'practicePerfectHandSummary':
      'A whole hand of melds finishes without ever opening.',
  'practiceJokerOutTitle': 'A joker as your last card',
  'practiceJokerOutSummary':
      'A joker cannot be thrown in play — but it can be your closing throw.',
  'practiceFiftyClaimTitle': 'Fifty timing',
  'practiceFiftyClaimSummary':
      'Claim Khamsin from the discard before the window closes.',
  'practiceFiftyScoringTitle': 'Fifty scoring',
  'practiceFiftyScoringSummary':
      'The reward for the winner and the penalty for the discarder.',
  'practiceStrictnessTitle': 'Table strictness tiers',
  'practiceStrictnessSummary':
      'What Coaching, Standard, Strict, and Table expect from you.',
  'practiceStrictPenaltyTitle': 'Strict: the +3 throw',
  'practiceStrictPenaltySummary':
      'On a Strict table, throwing a card the table can use costs +3.',
  'practiceTablePenaltyTitle': 'Table: +17 and out',
  'practiceTablePenaltySummary':
      'On a Table table, the same throw costs +17 and ends your round.',
  'practiceCardValuesPanelTitle': 'What your cards are worth',
  'practiceCardValuesIntro':
      'Opening adds up card values — here is what each card is worth. Scoring '
      'is different: it counts the cards left in your hand, not their values.',
  'practiceCardValuesNumberHeading': 'Number cards (2–10)',
  'practiceCardValuesNumberLine':
      'Worth the number on the card. A 7 is 7 points.',
  'practiceCardValuesFaceHeading': 'Ace, Jack, Queen, King',
  'practiceCardValuesFaceLine': 'Each worth 10 points.',
  'practiceCardValuesOutro': 'So three kings are 30, and a six is 6.',
  'practiceCardValue2': '= 2',
  'practiceCardValue5': '= 5',
  'practiceCardValue9': '= 9',
  'practiceCardValue10Each': 'Each = 10',
  'practiceMeldShapesPanelTitle': 'Sets and runs',
  'practiceMeldShapesIntro':
      'A meld is three or more cards in one of two shapes.',
  'practiceMeldShapesSetHeading': 'Set',
  'practiceMeldShapesSetLine':
      'Same rank, all different suits — like 7♠ 7♥ 7♦. Three or four cards.',
  'practiceMeldShapesRunHeading': 'Run',
  'practiceMeldShapesRunLine':
      'Same suit, in a row — like 5♥ 6♥ 7♥. Three or more cards.',
  'practiceMeldShapesOutro':
      'A set never repeats a suit; a run is one suit and must be consecutive.',
  'practiceMeldShapesSetCaption': 'Set — same rank',
  'practiceMeldShapesRunCaption': 'Run — same suit, in sequence',
  'practiceTheAcePanelTitle': 'The Ace',
  'practiceTheAceIntro':
      'The ace is the trickiest card to value. In a run it plays two ways.',
  'practiceTheAceHighHeading': 'High',
  'practiceTheAceHighLine':
      'After the king — J♣ Q♣ K♣ A♣ — the ace counts 10. That run is worth '
      '40.',
  'practiceTheAceLowHeading': 'Low',
  'practiceTheAceLowLine':
      'Before the two — A♠ 2♠ 3♠ 4♠ — the ace still counts 10, so the run '
      'is 19.',
  'practiceTheAceFlipHeading': 'The flip',
  'practiceTheAceFlipLine':
      'But once a low run reaches a five, the ace drops to 1. A♠ 2♠ 3♠ 4♠ 5♠ '
      'is worth 15, not 24.',
  'practiceTheAceOutro':
      'This is decided as the run is formed. Adding a 5 to a run already on '
      'the table does not change the ace.',
  'practiceTheAceHighCaption': 'Ace = 10 → worth 40',
  'practiceTheAceLowCaption': 'Ace = 10 → worth 19',
  'practiceTheAceFlipCaption': 'Ace drops to 1 → worth 15',
  'helpLearningTitle': 'New to Hareeg?',
  'helpLearningBody':
      'Step through short guided practice hands, or replay the first-run intro.',
  'practiceLessonCompleteTitle': 'Lesson complete!',
  'practiceLessonCompleteBody':
      'Nice — you showed the move. Replay it any time from the practice list.',
  'practiceBackToList': 'Back to practice',
  'practiceReplayLesson': 'Replay lesson',
  'practiceStepLabel': 'Step {step} of {total}',
  'practiceTurnRhythmStep1':
      'Your turn starts with a card: draw one from the stock.',
  'practiceTurnRhythmStep1Done': 'Card drawn — it joined your hand.',
  'practiceTurnRhythmStep2':
      'Now end your turn: pick a card you do not need and discard it.',
  'practiceTurnRhythmStep2Hint':
      'Drag the card you can spare onto the discard pile.',
  'practiceFirstMeldStep2':
      'Three or more cards that share a rank or run in one suit make a meld. Your hearts already line up: 9 through ace is one run worth 59 — past the 51 opening. Play it.',
  'practiceFirstMeldStep2Hint':
      'Tap all six hearts, then the gold meld chip — extras break the meld, and the undo pill takes a staged meld back.',
  'practiceFirstMeldStep2Done': 'Opened at 59 in a single play.',
  'practiceFirstMeldStep2Hold':
      'Staged — but only the full six-heart run reaches 51. The undo pill takes it back; then play all six.',
  'practiceFirstMeldStep3': 'Finish the turn: discard a card you do not need.',
  'practiceDiscardOpeningStep1':
      'Your queens are a ready 30, and you hold two more eights — West\'s eight completes the set. Together that is 54, past the 51 opening. Tap the pile to take it.',
  'practiceDiscardOpeningStep1Done':
      'The eight is pending: a taken card must earn its place this turn.',
  'practiceDiscardOpeningStep2':
      'The taken eight must be used before your turn ends: meld the three eights.',
  'practiceDiscardOpeningStep2Hint':
      'Tap the three eights, then the gold meld chip.',
  'practiceDiscardOpeningStep2Done':
      'Staged at 24 — the queens will push it past 51.',
  'practiceDiscardOpeningStep3':
      'Now the queens: 24 + 30 makes 54 and the opening seals.',
  'practiceDiscardOpeningStep3Done': 'Opened at 54 — two sets, one turn.',
  'practiceDiscardOpeningStep4': 'End your turn with a discard.',
  'practiceBaitStep1':
      'West\'s seven pairs with yours — but three sevens make 21, nowhere near the 51 you need to open. Leave it and draw from the stock.',
  'practiceBaitStep1Done': 'Good judgment — the bait stays on the pile.',
  'practiceBaitStep2': 'Bank the patience: end your turn with a discard.',
  'practiceOpeningStep1':
      'No single meld here reaches 51 — but melds can stack in one turn. Start with your kings; notice 30 is not enough on its own.',
  'practiceOpeningStep1Hint':
      'Tap the three kings, then the gold meld chip. Staged it wrong? The undo pill takes it back.',
  'practiceOpeningStep1Done':
      'Staged at 30. The table holds your melds until you reach 51.',
  'practiceOpeningStep2': 'Add the jacks to push the total past 51.',
  'practiceOpeningStep2Done': 'Opened at 60! The table is yours now.',
  'practiceOpeningStep3': 'Seal the opening: end your turn with a discard.',
  'practicePendingStep1':
      'You are open — your run and sevens already hold the table. West\'s four pairs with yours: tap the pile and see what taking commits you to.',
  'practicePendingStep1Done':
      'The four is pending. It must hit the table this turn — or go back.',
  'practicePendingStep2':
      'Here is the exit: until a pending card touches the table, tapping the pile hands it back.',
  'practicePendingStep2Hint':
      'You could meld it instead — a taken card must be used in a meld or cover before your turn ends.',
  'practicePendingStep2Done':
      'Returned — no harm, but no second chance: a returned card cannot be re-taken this turn.',
  'practicePendingStep3':
      'The four is off limits now, so the turn falls back to its start: draw from the stock.',
  'practicePendingStep4':
      'Now the real freedom: you opened already, so any value melds. Play your twos — six points, perfectly legal.',
  'practicePendingStep4Hint': 'Tap the three twos, then the gold meld chip.',
  'practicePendingStep4Done':
      'Melded for 6 — the numbers only matter before you open.',
  'practiceBenchmarkStep1':
      'West opened big: 75 on the table, so the bar is now 75 — not 51. Start your turn with a draw.',
  'practiceBenchmarkStep2':
      'Your hearts make a real run worth 54. Stage it and watch the table\'s answer.',
  'practiceBenchmarkStep2Hint': 'Tap the six hearts, then the gold meld chip.',
  'practiceBenchmarkStep2Done':
      'Staged at 54 — over the old 51, under West\'s 75. The table holds it but cannot open.',
  'practiceBenchmarkStep3':
      'Under the bar, staged melds are stuck — they cannot seal. Take the run back and build on it later.',
  'practiceBenchmarkStep3Hint':
      'Tap the undo pill — or the staged run itself — to take it back.',
  'practiceBenchmarkStep3Done':
      'Back in hand, nothing lost — a staged opening is never locked in.',
  'practiceBenchmarkStep4':
      'End the turn with a discard. The run keeps its value for a 75-point turn later.',
  'practiceSeqCoverStep1':
      'Covers stack: West\'s run ends at the ten, and you hold the jack AND the queen. Grow it by two.',
  'practiceSeqCoverStep1Hint':
      'Drag the J♦ onto West\'s diamond run, then the Q♦ — or select both and tap the run.',
  'practiceSeqCoverStep1Hold':
      'One on — the run reaches the jack now. The queen is its new neighbor: slide it on too.',
  'practiceSeqCoverStep1Done':
      'Two covers stacked — the run runs 8 through queen now.',
  'practiceSeqCoverStep2':
      'Same turn, different meld: West\'s eights miss the diamond, and the second deck gave you its twin. Fill the set.',
  'practiceSeqCoverStep2Hint':
      'Drag your 8♦ onto West\'s eights, or select it and tap the set.',
  'practiceSeqCoverStep2Done':
      'Three covers, two melds, one turn — every card you shed this way is one less to count against you.',
  'practiceSetCoverStep1':
      'Once you are open, every meld on the table can grow — that is a cover. West\'s kings miss clubs, and you hold it.',
  'practiceSetCoverStep1Hint':
      'Drag the K♣ onto West\'s kings, or select it and tap the set.',
  'practiceSetCoverStep1Done':
      'Covered. Four suits make a full set — nothing more can land on it.',
  'practiceCoverFinishStep': 'End your turn with a discard.',
  'practiceCoverBlockStep1':
      'Your ten of hearts completes West\'s tens — but you are not open to place it, and a cover can never be thrown away. It is stuck: discard another card.',
  'practiceCoverBlockStep1Hint':
      'Try it — drag the 10♥ to the pile or onto the tens; the table refuses both. Then discard any other card.',
  'practiceJokerIdentityStep1':
      'A joker is whatever you declare — once. Meld your two sevens with the joker and pick what it stands for.',
  'practiceJokerIdentityStep1Hint':
      'Tap both sevens and the joker, then the gold meld chip — a picker asks for the joker\'s identity. Either seven works.',
  'practiceJokerIdentityStep1Done':
      'Declared. The joker is exactly that card now — until someone reclaims it.',
  'practiceJokerReplaceStep1':
      'West\'s joker stands in for the seven of diamonds — and you hold the real one. Swap it: the joker comes to your hand.',
  'practiceJokerReplaceStep1Hint':
      'Drag your 7♦ onto West\'s sevens, or select it and tap the set. The exact represented card is the only legal swap.',
  'practiceJokerReplaceStep1Done':
      'Reclaimed — and look at your hearts: the 8 and 10 are one nine apart.',
  'practiceJokerReplaceStep2':
      'Your call: bridge the 8 and 10 of hearts with the joker as a nine, or bank it for later. Either way, a joker cannot be thrown away mid-round — end with a plain card.',
  'practiceJokerReplaceStep2Hint':
      'Tap the 8♥, 10♥ and joker, then the gold meld chip — or just drag a plain card to the pile.',
  'practiceJokerReplaceStep2Hold':
      'Bridged — the joker is a nine of hearts now. Seal the turn with a discard.',
  'practiceFinalDiscardStep1':
      'You are one play from the end — but no one wins by simply laying every card. Play your three nines.',
  'practiceFinalDiscardStep1Hint':
      'Tap the three nines, then the gold meld chip.',
  'practiceFinalDiscardStep1Done':
      'One card left — exactly what a finish needs.',
  'practiceFinalDiscardStep2':
      'Finishing always ends with a throw: discard the 5 of spades to go out.',
  'practiceFinalDiscardCompletion':
      'Round won — you can never meld your hand all the way to empty: the last card always leaves as a discard, never a play.',
  'practiceNormalFinishStep1':
      'Two melds and a spare card: this hand can finish cleanly. Play the queens.',
  'practiceNormalFinishStep1Done':
      'Queens down — the heart run will empty everything but one.',
  'practiceNormalFinishStep2': 'Now the heart run: all five in one play.',
  'practiceNormalFinishStep2Hint':
      'Tap the five hearts, then the gold meld chip.',
  'practiceNormalFinishStep3':
      'Go out: discard the 7 of spades and end the round.',
  'practiceNormalFinishCompletion':
      'The winner takes -1; every seat that never opened adds the full count of cards left in its hand — the number of cards, not their pip value. Going out early is defense for you and damage for them.',
  'practicePerfectHandTwos':
      'Your whole hand melds, yet totals only 47 — below the 51 you would need to open. Stage it set by set anyway: play the four twos.',
  'practicePerfectHandTwosHint': 'Tap the four twos, then the gold meld chip.',
  'practicePerfectHandTwosDone': 'Twos staged — 8 so far, still short of 51.',
  'practicePerfectHandThrees': 'Add the four threes to the staged opening.',
  'practicePerfectHandThreesHint':
      'Tap the four threes, then the gold meld chip.',
  'practicePerfectHandThreesDone': 'Threes staged — 20 now, still below 51.',
  'practicePerfectHandFours': 'Add the three fours.',
  'practicePerfectHandFoursHint':
      'Tap the three fours, then the gold meld chip.',
  'practicePerfectHandFoursDone':
      'Fours staged — 32, the bar is still out of reach.',
  'practicePerfectHandFives': 'Add the three fives — your last set.',
  'practicePerfectHandFivesHint':
      'Tap the three fives, then the gold meld chip.',
  'practicePerfectHandFivesDone':
      'Every set is staged at 47 — you never reached 51, yet only the king is left.',
  'practicePerfectHandStep2':
      'Finishing still ends with a throw: discard the king to go out.',
  'practicePerfectHandCompletion':
      'Round won — you staged every set and never reached 51, but melding everything except your last card and throwing that card finishes the round, with no opening needed. The seats that never opened still pay their full hand.',
  'practiceJokerOutStep1':
      'You are one play from the end: your eights complete the set, leaving only the joker. Play the three eights.',
  'practiceJokerOutStep1Hint': 'Tap the three eights, then the gold meld chip.',
  'practiceJokerOutStep1Done':
      'Eights down — only the joker is left in your hand.',
  'practiceJokerOutStep2':
      'A joker can never be thrown away during play — but this is the close, and a closing throw is the one exception. Discard the joker to go out.',
  'practiceJokerOutStep2Hint':
      'Drag the joker to the pile — the only time the pile accepts it.',
  'practiceJokerOutCompletion':
      'Round won — a joker cannot be discarded while the round runs, but the finishing throw may be a joker. The last card always leaves your hand.',
  'practiceFiftyClaimStep1':
      'West just threw the 8 of diamonds — your eights meet it, your twos follow, and the queen stays back to throw. That discard is claimable: call Fifty before the timer runs out.',
  'practiceFiftyClaimStep1Hint':
      'Tap the flame ring to call Fifty — tapping the card itself just picks it up. Practice holds the ring at 3 — a real table never waits.',
  'practiceFiftyClaimStep2':
      'Claimed — the eight is in your hand and the clock is gone. Now prove the call: meld the three eights.',
  'practiceFiftyClaimStep2Hint':
      'Tap both eights and the claimed 8♦, then the gold meld chip. The claimed card must end the turn on the table.',
  'practiceFiftyClaimStep2Done':
      'The claimed card found its meld — half the proof is down.',
  'practiceFiftyClaimStep3': 'Keep laying it down: the twos.',
  'practiceFiftyClaimStep4':
      'Seal the Fifty: throw the queen and take the round.',
  'practiceFiftyClaimCompletion':
      'Claimed and proven — you laid the finish down yourself, and the round is yours.',
  'practiceFiftyScoringStep1':
      'Same claim, new lens: watch what Fifty does to the score sheet. Claim West\'s 5 of hearts before the timer dies.',
  'practiceFiftyScoringStep2':
      'Prove it: meld the three fives — the claimed card leads them.',
  'practiceFiftyScoringStep2Hint':
      'Tap both fives and the claimed 5♥, then the gold meld chip.',
  'practiceFiftyScoringStep3':
      'Throw the king — and watch what it does to the score sheet.',
  'practiceFiftyScoringCompletion':
      'Fifty pays double-edged: you score -3, and West — who threw the card — adds their leftover cards plus 3. (First dealt round is the exception: the winner takes -1 there.)',
  'practiceFiftyMissed':
      'The window closed — Fifty waits for no one. Restart and claim faster.',
  'practiceRestartLesson': 'Restart lesson',
  'practiceTiersIntro':
      'Four ways to run a table — same rules, different mercy.',
  'practiceTiersGotIt': 'Got it',
  'practiceTierCoachingBody':
      'Illegal moves are blocked and the live coach offers hints. Learn here.',
  'practiceTierStandardBody':
      'Illegal moves are blocked, no hints. The quiet default.',
  'practiceTierStrictBody':
      'Selected mistakes go through and cost +3 — you stay in the round, and memory rules apply.',
  'practiceTierTableBody':
      'House rules: mistakes cost +17 and you sit out the rest of the round.',
  'practiceStrictPenaltyStep1':
      'Same trapped ten — but this is a Strict table. Standard blocked this throw; Strict lets it land as a paid mistake. Throw the 10♥ on purpose and watch what it costs.',
  'practiceStrictPenaltyStep1Hint':
      'Drag the 10♥ to the pile — it lands, then snaps back and adds +3 to your score. That penalty finishes the lesson.',
  'practiceStrictPenaltyStep1Done':
      'Felt it — +3 and the ten bounced back. Strict charges the mistake but keeps you in the round.',
  'practiceStrictPenaltyCompletion':
      'On a Strict table, throwing a card the table can use is allowed — but it costs +3 instead of being blocked. The card came back to your hand, yet the points stuck. Standard would have refused the throw outright; Strict makes you pay for it.',
  'practiceTablePenaltyStep1':
      'The same throw, one table harsher. On a Table table it is allowed too — throw the 10♥ on purpose and watch the full price land.',
  'practiceTablePenaltyStep1Hint':
      'Drag the 10♥ to the pile — it goes through, adds +17, and takes you out of the round.',
  'practiceTablePenaltyStep1Done':
      'There it is — +17 and you are out of the round. The harshest table charges everything at once.',
  'practiceTablePenaltyCompletion':
      'On a Table table the same throw costs +17 and you are out of the round — the harshest table. The card leaves your hand for good and your seat sits out the rest of the round.',
  'updateAvailableTitle': 'Version {version} is available',
  'updateInstalledVersion': 'You have {version}.',
  'updateDownload': 'Download',
  'updateReleaseNotes': 'Release notes',
  'updateSkipVersion': 'Skip this version',
  'updateLater': 'Later',
  'updateCouldNotOpenLink': 'Could not open the link.',
  'updatesSectionTitle': 'Updates',
  'updatesSectionDescription': 'How the app hears about new versions.',
  'updateCheckAutomatically': 'Check for updates automatically',
  'updateCheckAutomaticallyDescription':
      'Asks GitHub for the latest release when you open the app or come back to it. Nothing about you is sent.',
  'updateAutoCheckOn': 'Automatic checks',
  'updateAutoCheckOff': 'Manual checks only',
  'checkForUpdates': 'Check for updates',
  'updateChecking': 'Checking…',
  'updateUpToDate': "You're up to date.",
  'updateCheckFailed': 'Could not check. Try again when you are online.',
  'updateStoreManaged': 'Updates come through Google Play.',
  'updateOpenStore': 'Open Google Play',
  'updateViewOffer': 'View update',
  'updateVersionUnknown': 'unknown',
  'updateEarlierReleasesUnlisted': 'Earlier releases are not listed.',
  // How a match is won.
  'practiceMatchWinTitle': 'How a match is won',
  'practiceMatchWinSummary':
      'Reach 31 points and you are out. The last player left wins.',
  'practiceMatchWinIntro':
      'A match runs over many rounds. Points count against you, and the last player left wins.',
  'practiceMatchWinPointsHeading': 'Points',
  'practiceMatchWinPointsLine':
      'In a normal finish, the round winner loses one point. Every other player adds one point for each card left in hand.',
  'practiceMatchWinOutHeading': 'Out at 31',
  'practiceMatchWinOutLine':
      'After a round, anyone with 31 points or more is out of the match. The others play on, but if you are out, the match ends for you.',
  'practiceMatchWinStarterHeading': 'Who starts the next round',
  'practiceMatchWinStarterLine':
      'The player who won the round. The starter gets 15 cards and skips the first draw.',
  'practiceMatchWinDrawHeading': 'When the stock runs out',
  'practiceMatchWinDrawLine':
      'With no cards left to draw, the round is a draw, unless the next player can finish with the last discard.',
  'practiceMatchWinDrawAfterLine':
      'A draw changes no scores, and the same player starts again.',
  'practiceMatchWinOutro':
      'So a small hand is safer: if someone else finishes first, you pay for fewer cards.',
  // Asking for a reset.
  'practiceRoundResetTitle': 'Asking for a reset',
  'practiceRoundResetSummary':
      'Dealt too many duplicates? The table can vote for a new deal.',
  'practiceRoundResetIntro':
      'With two decks in play, you can be dealt the same card twice. A set cannot use both, so a hand full of duplicates is hard to open. After the deal, the table waits while you decide whether to ask for a new one, even when another player starts.',
  'practiceRoundResetPairsHeading': 'Four pairs',
  'practiceRoundResetPairsLine':
      'Four pairs of identical cards, the same number and suit, are enough to ask.',
  'practiceRoundResetJokerHeading': 'Three pairs and a joker',
  'practiceRoundResetJokerLine':
      'Three pairs are enough if you also hold a joker. Two pairs and two jokers are not.',
  'practiceRoundResetVoteHeading': 'The vote',
  'practiceRoundResetVoteLine':
      'Every other player votes. The reset passes when at least half of them agree: 2 of 3 at a full table.',
  'practiceRoundResetAfterHeading': 'What happens next',
  'practiceRoundResetAfterLine':
      'If it passes, everyone gets new cards. The scores, the round and the starter stay the same.',
  'practiceRoundResetRefusedLine':
      'If it is refused, you play the hand you have, and you cannot ask again this round.',
  'practiceRoundResetOutro':
      'Opponents can ask too. Agree when your own hand is weak, and refuse when it is strong.',
  'roundResetOfferTitle': 'Too many duplicates',
  'roundResetOfferBody':
      'You can ask the table for a new deal. At least half of the other players must agree.',
  'roundResetAsk': 'Ask for a reset',
  'roundResetKeep': 'Keep my hand',
  'roundResetYouAsked': 'You asked for a reset',
  'roundResetVoteBody':
      'Too many duplicates in that hand. Do you agree to a new deal?',
  'roundResetAgree': 'Agree',
  'roundResetRefuse': 'Refuse',
  'roundResetPassed': 'Agreed. Dealing again.',
  'roundResetRefused': 'Refused. Play on.',
  // Keep a cover for a Fifty.
  'practiceFiftyCoverTitle': 'Keep a cover for a Fifty',
  'practiceFiftyCoverSummary':
      'Two cards can make a Fifty when one is a cover you kept.',
  'practiceFiftyCoverStep1':
      'You hold two cards, the 9♣ and the 4♥. The 9♣ already fits your 6-7-8 of clubs, but you kept it. West just threw the 10♣: call Fifty before the timer runs out.',
  'practiceFiftyCoverStep2':
      'The 10♣ does not fit your run yet. Lay the 9♣ on it first.',
  'practiceFiftyCoverStep2Hint': 'Drag the 9♣ onto your 6-7-8 of clubs.',
  'practiceFiftyCoverStep2Done':
      'Your run now ends at the 9♣, so the 10♣ fits.',
  'practiceFiftyCoverStep3': 'Now lay the 10♣ you claimed on the same run.',
  'practiceFiftyCoverStep3Hint': 'Drag the 10♣ onto your club run.',
  'practiceFiftyCoverStep4': 'Throw the 4♥ to finish the round.',
  'practiceFiftyCoverStep4Hint': 'Drag the 4♥ onto the discard pile.',
  'practiceFiftyCoverCompletion':
      'A Fifty from two cards. If you had laid the 9♣ earlier, the 10♣ would have been a cover, and a cover cannot be thrown. The risk: if someone else finishes first, a kept card counts against you.',
};

const _arabicValues = {
  'appTitle': 'طاولة حريق',
  'homeTitle': 'طاولة حريق',
  'newGame': 'مباراة جديدة',
  'continueGame': 'متابعة اللعب',
  'settings': 'الإعدادات',
  'rulesHelp': 'القوانين والتعليم',
  'noSavedMatch': 'لا توجد مباراة محفوظة حالياً.',
  'checkingSavedMatch': 'جاري التحقق من وجود مباراة محفوظة...',
  'abandonSavedMatch': 'حذف المباراة المحفوظة',
  'classicModeDescription':
      'أربعة لاعبين، رزمتين من الأوراق، والحد الأدنى للنزول هو 51 نقطة.',
  'setupTitle': 'تجهيز المباراة',
  'startTable': 'ابدأ الطاولة',
  'couldNotSaveSetup':
      'تعذر حفظ إعدادات اللعبة. لا يزال بإمكانك بدء اللعب بالإعدادات المحددة.',
  'humanSeat': 'أنت',
  'stock': 'كومة السحب',
  'discard': 'ساحة الرمي',
  'drawStock': 'اسحب ورقة من الكومة',
  'takeBackMelds': 'استرجع أوراق الطاولة إلى يدك',
  'undoTablePlays': 'تراجع',
  'settingsTitle': 'الإعدادات',
  'helpTitle': 'القوانين والتعليم',
  'helpIntro':
      'لعبة الحريق هي لعبة أوراق تكتيكية كلاسيكية تُلعب بأربعة لاعبين وباستخدام رزمتي أوراق كاملتين مع الجواكر. الهدف الأساسي هو إفراغ يدك تماماً من الأوراق عبر تشكيل مجموعات قانونية، أو اقتناص ورقة يرميها الخصم لإعلان "الحريق" (خمسين) وتحقيق فوز ساحق.',
  'helpSetupTitle': 'التوزيع والترتيب الأولي',
  'helpSetupBody':
      'أربعة لاعبين: أنت وثلاثة من الكمبيوتر، ويدور اللعب عكس عقارب الساعة. يبدأ التطبيق برزمتين وجوكرين لتكفي الأوراق أربعة لاعبين. يأخذ كل لاعب 14 ورقة، ويأخذ صاحب البداية 15 ورقة ولا يسحب في دوره الأول.',
  'helpTurnFlowTitle': 'سير وتتابع الدور',
  'helpTurnFlowBody':
      'يبدأ صاحب البداية باللعب مباشرة دون سحب. أما بقية الأدوار فتبدأ بالسحب من كومة السحب أو بأخذ آخر رمية. الورقة المأخوذة تصبح معلقة: يمكنك استخدامها في مجموعة أو تغطية في أي وقت من الدور، لكن الدور لا ينتهي وهي غير مستخدمة، ولا يمكن أن تكون هي رمية نهاية الدور. ويمكنك إرجاعها ما دمت لم تستخدمها.',
  'helpRoundResetTitle': 'إعادة التوزيع',
  'helpRoundResetBody':
      'قبل أن يلعب أحد، يمكن للاعب معه أربعة أزواج من الأوراق المتطابقة، أو ثلاثة أزواج وجوكر، أن يطلب إعادة التوزيع. يصوّت كل لاعب آخر، ويُقبل الطلب إذا وافق نصفهم على الأقل. تبقى النقاط والجولة وصاحب البداية كما هي. وإذا رُفض الطلب فلا يمكن لذلك اللاعب أن يطلب مرة أخرى في هذه الجولة.',
  'helpOpeningTitle': 'شرط النزول الأول (51)',
  'helpOpeningBody':
      'شرط الافتتاح (النزول الأول) هو 51، ويمكن اختيار 75 من إعدادات المباراة. تفتتح بإنزال مجموعة جديدة أو أكثر يبلغ مجموع قيمها الشرط الحالي، ولا تُحسب التغطيات في الافتتاح. أول من يفتتح يملك حد الافتتاح ويمكنه رفعه حتى يفتتح لاعب ثانٍ، ثم يثبت الحد.',
  'helpCoversTitle': 'تركيب الأوراق (التغطية)',
  'helpCoversBody':
      'ورقة التغطية هي ورقة يمكن إضافتها الآن إلى مجموعة موجودة على الطاولة. في السلاسل تصلح الورقة المجاورة مباشرة فقط، وبعد إضافتها قد تصبح الورقة التي تليها تغطية أيضاً. لا يمكن عادةً رمي ورقة التغطية، سواء افتتح اللاعب أم لم يفتتح، لكنها يمكن أن تكون الرمية الأخيرة عند الإنهاء.',
  'helpJokersTitle': 'قوة واستخدام الجوكر',
  'helpJokersBody':
      'يمثل الجوكر ورقة محددة عند إنزاله في مجموعة أو تغطية. إذا كان يصلح لأكثر من ورقة فعليك أن تختار، أما الكمبيوتر فيختار بطريقة ثابتة. يمكن لمن افتتح أن يستبدل جوكراً على الطاولة بالورقة التي يمثلها ويأخذ الجوكر. لا يُرمى الجوكر أثناء اللعب العادي أبداً، لكن يمكن أن يكون الرمية الأخيرة.',
  'helpFiftyTitle': 'إعلان الحريق (خمسين - Khamsin)',
  'helpFiftyBody':
      'بعد كل رمية، لا يستطيع إعلان الخمسين إلا اللاعب التالي مباشرة، وقبل انتهاء المؤقت. الإعلان يأخذ الورقة المرمية إلى اليد، ثم يثبت اللاعب الإنهاء دون مؤقت: مجموعات أو تغطيات بأي ترتيب. يجب أن تنزل الورقة المأخوذة في مجموعة أو تغطية، ولا يجوز رميها. في وضعي التدريب والقياسي يظهر زر الخمسين فقط عندما يكون الإنهاء ممكناً، ولا يمكن إنهاء الدور دون إثبات. في الوضع الصارم يكلف إنهاء الدور دون إثبات +3 وينتهي الدور عادياً، وفي وضع الطاولة يخرج اللاعب من الجولة. إذا فات المؤقت فما زال بإمكان اللاعب أخذ الورقة أخذاً عادياً إن كان ذلك قانونياً، لكن الإنهاء يُحسب عادياً لا خمسين.',
  'helpScoringTitle': 'نهاية الجولة وحساب النقاط',
  'helpScoringBody':
      'الفائز بإنهاء عادي يسجل -1. في الخمسين يسجل الفائز -3 (أو -1 في الجولة الأولى)، ويضيف من رمى الورقة عدد أوراقه الباقية زائد 3. ويضيف بقية اللاعبين عدد أوراقهم الباقية؛ العبرة بعدد الأوراق لا بقيمها. الجولة التي تنتهي بالتعادل لا تغيّر النقاط. يخرج من المباراة كل من بلغ 31 نقطة أو أكثر، ويفوز آخر لاعب باقٍ.',
  'helpMistakePresetsTitle': 'قوانين الطاولة والأخطاء',
  'helpMistakePresetsBody':
      'وضعا التدريب والقياسي يمنعان الحركات غير القانونية. الوضع الصارم يسمح بأخطاء محددة مع +3 ويبقي اللاعب في الجولة. وضع الطاولة يسمح بأخطاء محددة مع +17 ويخرج اللاعب من الجولة الحالية. رمي الجوكر أثناء اللعب العادي ممنوع في كل المستويات.',
  'helpPauseResumeTitle': 'إدارة وتحكم المباراة',
  'helpPauseResumeBody':
      'يحفظ التطبيق المباراة على جهازك أثناء اللعب، عند كل تغيير آمن على الطاولة. "متابعة اللعب" تعيد الأيدي وكومة السحب وساحة الرمي ومرحلة الدور والورقة المعلقة والإعدادات كما كانت. أما "حذف المباراة المحفوظة" فيمسح الحفظ من الجهاز.',
  'helpPlannedModesTitle': 'ميزات قادمة في التحديثات',
  'helpPlannedModesBody':
      'نخطط لإضافة حريق 14 وطور مخصص للخمسينات لاحقاً. الإصدار الأول يركز على الحريق الكلاسيكي.',
  'splashTagline': 'لعبة الأوراق التكتيكية الأشهر برزمتين وجواكر.',
  'splashTapToContinue': 'اضغط للاستمرار',
  'scores': 'جدول الترتيب',
  'pauseTable': 'إيقاف مؤقت',
  'skipToNextRound': 'التخطي إلى الجولة التالية',
  'scoresTitle': 'ترتيب المتسابقين',
  'pauseTitle': 'تم إيقاف الطاولة مؤقتاً',
  'resumeTable': 'مواصلة اللعب',
  'leaveTable': 'الخروج للقائمة',
  'pauseInMatchControls': 'التحكم في الطاولة',
  'motionSpeedLabel': 'سرعة تحرك الأوراق',
  'fastCpuTurns': 'لعب سريع للكمبيوتر',
  'fastCpuTurnsDescription':
      'تقصير انتظار الكمبيوتر وحركة أوراقه لتنتهي أدوار الخصوم أسرع.',
  'hapticsLabel': 'الاهتزاز (Haptic)',
  'hapticsHelp': 'تفعيل اهتزاز الجهاز عند التفاعل مع الأوراق.',
  'soundLabel': 'المؤثرات الصوتية',
  'soundHelp': 'تشغيل أصوات تحريك الأوراق والإعلانات على الطاولة.',
  'highContrastCards': 'إشارات عالية التباين',
  'highContrastCardsDescription':
      'إبراز أوضح للأوراق المظللة ونوافذ الطاولة دون تغيير رسوم الأوراق المختارة.',
  'aboutLicenses': 'التراخيص والمكونات الحرة',
  'aboutHeader': 'حول طاولة حريق',
  'aboutBody':
      'حريق سوداني مفتوح المصدر، يعمل دون اتصال، وبدون إعلانات. المصدر على GitHub.',
  'whyThisExistsHeader': 'لماذا صنعتُ هذا التطبيق',
  'whyThisExistsBody':
      'برمجتُ «طاولة حريق» لأنني سئمتُ من تطبيق حريق لا يحترم من يجلس ليلعبه.\n\nكان فيه إعلانات، فتحمّلتها. ثم في إحدى المباريات، وأنا غير متصل بالإنترنت، رمى على الشاشة مربّعًا أبيضَ فارغًا وأجبرني على الانتظار «لمشاهدة» إعلانٍ لن يُحمَّل أبدًا. لا إنترنت، ولا إعلان، ولا شيء على الإطلاق. أوقف لعبتي ليُريني فراغًا، ولم يحصلوا حتى على مقابلٍ لتلك المقاطعة.\n\nعندها اتّخذتُ قراري. إذا كان تطبيقٌ يقطع عليك لعبةً تستمتع بها ليعرض شاشة تحميلٍ بلا طائل، فإن الحدّ الأدنى قد بلغ الأرض. لذلك صنعتُ تطبيقي بنفسي.\n\n«طاولة حريق» يعمل دون اتصال بالإنترنت في المقام الأول، وبلا إعلانات. لا يقاطع جولتك ليُسلّي نفسه. الشيء الوحيد الذي يرسله هو تقريرٌ عن خلل، وفقط حين تضغط الزر أو يحدث تعطّل. لا اسمك، ولا بياناتك، ولا في وسط اللعب أبدًا.',
  'licensesThemesHeader': 'سمات الأوراق',
  'licensesSoundsHeader': 'المؤثرات الصوتية المستخدمة',
  'kenneyCasinoAudio': 'حزمة أصوات الكازينو من Kenney',
  'kenneyCasinoAudioAttribution': 'مرخصة تحت رخصة المشاع الإبداعي (CC0 1.0).',
  'kenneyCasinoAudioUrl': 'https://kenney.nl/assets/casino-audio',
  'licensesFontsHeader': 'الخطوط',
  'fontReemKufiAttribution':
      'خط ريم كوفي من خالد حسني وسانتياغو أوروزكو، برخصة SIL للخطوط المفتوحة 1.1.',
  'fontPlexArabicAttribution':
      'خط IBM Plex Sans Arabic من IBM، برخصة SIL للخطوط المفتوحة 1.1.',
  'licensesFooter':
      'تحتفظ الملفات المضمنة بتراخيصها الأصلية CC0 / الملكية العامة.',
  'playMeld': 'أنزل المجموعة',
  'sortByRank': 'ترتيب حسب الرتبة (الأرقام)',
  'sortBySuit': 'ترتيب حسب الفئة (النوع)',
  'sortManual': 'ترتيب يدوي حر',
  'sortByRankDescription':
      'ترتيب الأوراق حسب قيمتها ليسهل عليك رؤية المجاميع المتشابهة.',
  'sortBySuitDescription':
      'تجميع الأوراق حسب نوعها (قلوب، بستوني...) لمساعدتك في بناء المتواليات السلسة.',
  'sortManualDescription':
      'الاحتفاظ بالأوراق في الأماكن التي تضعها فيها بنفسك تماماً.',
  'tableRules': 'قوانين الطاولة الحالية',
  'tableRulesDescription': 'المعطيات والإعدادات التي تحكم جلسة اللعب الحالية.',
  'deckCount': 'عدد رزم الأوراق',
  'fiftyTimer': 'مهلة إعلان الحريق',
  'fiftyLapsedFinishOnly':
      'أُغلقت نافذة الخمسين. كومة السحب فارغة: خذ الرمية فقط لإنهاء يدك، أو أعدها لتنتهي الجولة.',
  'handSort': 'الترتيب الافتراضي',
  'handSortDescription':
      'طريقة الترتيب التي تُطبق تلقائياً فور توزيع الأوراق في يدك.',
  'tableStrictnessTitle': 'مستوى صرامة القوانين',
  'tableStrictnessSectionDescription':
      'تحدد كيفية قيام الحكم بالتحقق من الحركات واحتساب العقوبات على الأخطاء.',
  'strictnessLockedActiveMatch':
      'مستوى الصرامة مقفل أثناء المباراة. غادر الطاولة وابدأ مباراة جديدة لتغييره.',
  'look': 'المظهر',
  'lookDescription':
      'تخصيص أشكال وألوان الأوراق والسمات البصرية عالية التباين.',
  'feel': 'التحكم والاستجابة',
  'feelDescription':
      'ضبط الاهتزازات، التنبيهات الصوتية، وسرعة تفكير الكمبيوتر.',
  'language': 'اللغة / Language',
  'languageDescription': 'اختر لغة واجهة التطبيق.',
  'englishLanguage': 'English (الإنجليزية)',
  'arabicLanguage': 'العربية',
  'tableSurface': 'مظهر خلفية الطاولة',
  'tableSurfaceDescription': 'اختر لون ونوع خامة سطح طاولة اللعب.',
  'themeLockedActiveMatch':
      'يتم قفل تخصيص المظهر مؤقتاً أثناء اللعب لتفادي تشتت الانتباه.',
  'codeRendered': 'برمجي بالكامل',
  'bundledAsset': 'ملف ناقل مدمج',
  'smallTableReady': 'تم تحسين وتنسيق الواجهة لتناسب شاشات الهواتف القياسية.',
  'compactQaPending': 'لم يُختبر بعد على الشاشات الصغيرة.',
  'cpuDifficulty': 'مستوى ذكاء المنافسين',
  'beginner': 'كمبيوتر مبتدئ',
  'casual': 'كمبيوتر متوسط',
  'skilled': 'كمبيوتر محترف',
  'expert': 'كمبيوتر خبير جداً',
  'firstStarter': 'بادئ التوزيع الأول',
  'youStart': 'يبدأ اللاعب (أنت) أولاً',
  'random': 'اختيار عشوائي',
  'openingRequirement': 'حد النزول الأدنى',
  'jokers': 'أوراق الجوكر',
  'historyTitle': 'سجل المباريات',
  'historyMenuLabel': 'السجل',
  'historyEmptyTitle': 'لا توجد مباريات محفوظة بعد',
  'historyEmptyBody':
      'أكمل مباراة حتى يظهر فائز، وستُحفظ هنا مع الإعدادات التي لعبت بها وكيف انتهت.',
  'historyLoadFailedRetryableTitle': 'تعذر فتح السجل',
  'historyLoadFailedRetryableBody':
      'لم نتمكن من قراءة مبارياتك المحفوظة الآن. ما زالت موجودة — حاول مرة أخرى.',
  'historyLoadFailedCorruptTitle': 'تعذّر قراءة السجل المحفوظ',
  'historyLoadFailedCorruptBody':
      'بيانات السجل المخزّنة تالفة ولا يمكن فتحها. إعادة المحاولة لن تغيّر ذلك.',
  'historyRetry': 'حاول مرة أخرى',
  'historyCancel': 'إلغاء',
  'historyDelete': 'حذف',
  'historyDeleteTooltip': 'احذف هذه المباراة',
  'historyDeleteConfirmTitle': 'حذف هذه المباراة؟',
  'historyDeleteConfirmBody':
      'سيُحذف ملخّصها وإعادتها معاً. لا يمكن التراجع عن هذا.',
  'historyDeleteFailedRetryable':
      'تعذّر حذف هذه المباراة الآن. ما زالت هنا — حاول مرة أخرى.',
  'historyDeleteFailedCorrupt':
      'تعذّر قراءة السجل المحفوظ، لذا لا يمكن حذف هذه المباراة. إعادة المحاولة لن تغيّر ذلك.',
  'historyReplayAvailable': 'الإعادة محفوظة',
  'historyReplayUnavailable': 'الإعادة غير متاحة',
  'replayTitle': 'الإعادة',
  'replayBack': 'رجوع',
  'replayLoading': 'جارٍ إعادة بناء المباراة…',
  'replayFirst': 'الانتقال إلى البداية',
  'replayPrevious': 'الخطوة السابقة',
  'replayNext': 'الخطوة التالية',
  'replayLast': 'الانتقال إلى النهاية',
  'replayPreviousRound': 'الجولة السابقة',
  'replayNextRound': 'الجولة التالية',
  'replaySeek': 'التنقل خلال المباراة',
  'replayDeal': 'توزيع اليد',
  'replayRetry': 'إعادة المحاولة',
  'replayUnavailableTitle': 'تعذّر فتح هذه الإعادة',
  'replayReasonDataUnusable':
      'ملف الإعادة المحفوظ لهذه المباراة مفقود أو غير قابل للقراءة. يبقى ملخّص المباراة، لكن لم تعد الإعادة ممكنة.',
  'replayReasonReconstructionFailed':
      'تعذّر إعادة بناء المباراة من ملف الإعادة المحفوظ. يبقى ملخّص المباراة، لكن لم تعد الإعادة ممكنة.',
  'replayReasonMetadataInvalid':
      'ملف الإعادة لا يطابق المباراة التي يصفها، وعرضه سيُظهر شيئًا خاطئًا. يبقى ملخّص المباراة، لكن لم تعد الإعادة ممكنة.',
  'replayLoadFailedRetryable':
      'تعذّر تحميل الإعادة الآن. غالبًا ما تنجح المحاولة التالية.',
  'replayLoadFailedCorrupt':
      'تعذّرت قراءة سجل المباريات. إعادة الفتح لن تساعد — البيانات المخزّنة نفسها تالفة.',
  'replayCoachTitle': 'التحليل',
  'replayCoachQuiet': 'لا شيء يستحق الإشارة إليه في هذه النقلة.',
  'replayCoachNothingToReview': 'انتقل إلى نقلة مُنفّذة لعرض التحليل.',
  'replayVerbosityNarrateAll': 'شرح كل شيء',
  'replayVerbosityLabel': 'مستوى تفصيل الشرح',
  'replayVerbosityKeyMoments': 'اللحظات المهمة',
  'replayVerbosityClearMistakes': 'الأخطاء الواضحة فقط',
  'replayCardDeathWarnings': 'تنبيهات الأوراق المنتهية',
  'settingsReviewCardDeathWarningsDescription':
      'نبّه عندما تكون كل نسخ ورقة مطلوبة مرئية بالفعل.',
  'replayOverrideNote': 'تم التغيير لهذه الإعادة فقط.',
  'settingsReviewTitle': 'المراجعة والتحليل',
  'settingsReviewSubtitle':
      'مقدار ما يقوله مدرّب التحليل أثناء إعادة مباراة منتهية.',
  'replayActionUnknown': 'نفّذ نقلة',
  'replayUnnamedCard': 'ورقة',
  'replayWinnerLabel': 'الفائز',
  'branchStart': 'أكمل اللعب من هنا',
  'branchUnavailableComplete':
      'المباراة محسومة عند هذه الخطوة، فلم يبقَ ما يمكن لعبه.',
  'branchEntryTitle': 'أكمل اللعب من هنا',
  'branchEntryBody':
      'تولَّ مقعد الجنوب من هذا الموضع بالضبط وأكمل المباراة أمام خصوم '
      'أحياء. لا يُحفظ أي شيء تفعله هنا، ويبقى سجلك وإحصاءاتك كما هي '
      'تمامًا.',
  'branchEntryBlind': 'العب دون كشف',
  'branchEntryBlindNote':
      'تبقى أيدي الخصوم مخفية، تمامًا كما في المباراة الحقيقية.',
  'branchEntryStudy': 'وضع الدراسة',
  'branchEntryStudyNote':
      'كل أيدي الخصوم مكشوفة. رؤيتها لا تغيّر شيئًا في طريقة لعبهم.',
  'branchEntryCancel': 'ليس الآن',
  'branchSandboxBadge': 'تجربة',
  'branchExitSandbox': 'اخرج من التجربة',
  'branchExitTitle': 'هل تخرج من هذه التجربة؟',
  'branchExitBody':
      'لقد أكملت اللعب من نقطة التفرّع. الخروج يتخلّص من كل ما جرى هنا '
      'ويعيدك إلى الإعادة.',
  'branchExitConfirm': 'تخلَّص وعُد',
  'branchExitCancel': 'تابع اللعب',
  'branchPauseTitle': 'التجربة متوقفة مؤقتًا',
  'branchResume': 'استئناف',
  'branchRestart': 'أعد البدء من نقطة التفرّع',
  'branchReturnToReplay': 'العودة إلى الإعادة',
  'branchCoachToggle': 'المدرب المباشر',
  'branchCompletionTitle': 'انتهت التجربة',
  'branchCompletionBody':
      'كانت هذه تجربة فقط: لم يُحفظ أي شيء، وسجلك وإحصاءاتك دون تغيير.',
  'branchStudyHandClose': 'إغلاق',
  'historyCoachOn': 'كان المدرب مفعّلاً',
  'historyCoachOff': 'بدون مدرب',
  'historySetupHeading': 'الإعدادات',
  'historyOutcomeHeading': 'النتيجة',
  'historyWinnerLabel': 'الفائز',
  'historyPlacementLabel': 'مركزك',
  'statisticsTitle': 'الإحصائيات',
  'statisticsMenuLabel': 'إحصائياتي',
  'statisticsEmptyTitle': 'لا توجد إحصائيات بعد',
  'statisticsEmptyBody':
      'أكمل مباراة وستبدأ أرقامك من هنا — نسبة الفوز والمركز ومعدلات الخمسين وفارق النقاط.',
  'statsOverallHeading': 'الإجمالي',
  'statsByDifficultyHeading': 'حسب مستوى الكمبيوتر',
  'statsByStrictnessHeading': 'حسب صرامة الطاولة',
  'statsByCoachHeading': 'حسب التدريب',
  'statsCoachOnGroup': 'المدرب مفعّل',
  'statsCoachOffGroup': 'المدرب متوقف',
  'statsGamesPlayed': 'المباريات الملعوبة',
  'statsWinRate': 'نسبة الفوز',
  'statsAveragePlacement': 'متوسط المركز',
  'statsFiftyAttemptRate': 'معدل محاولة الخمسين',
  'statsFiftySuccessRate': 'معدل نجاح الخمسين',
  'statsAverageMargin': 'متوسط الفارق',
  'statsMarginDirection':
      'القيمة الموجبة تعني أنك أنهيت المباراة متقدماً على أقوى منافسيك.',
  'houseRules': 'قوانين البيت/الجلسة',
  'edit': 'تعديل الإعدادات',
  'normal': 'سرعة عادية',
  'fast': 'سريع',
  'reduced': 'حركة أقل',
  'normalMotion': 'حركة عادية طبيعية',
  'fastMotion': 'حركة متسارعة',
  'reducedMotion': 'حركة أقل',
  'normalMotionHint': 'تنتقل الأوراق عبر الطاولة بإيقاع مريح.',
  'fastMotionHint': 'حركة أسرع للأوراق وانتظار أقصر بين الأدوار.',
  'reducedMotionHint':
      'تظهر الأوراق في مكانها بدل أن تنتقل إليه، ويبقى الانتظار بين الأدوار عادياً.',
  'osReducedMotionHint':
      'جهازك مضبوط على حركة أقل، فتظهر الأوراق في مكانها مهما اخترت هنا.',
  'sandlineLounge': 'صالون الرمال',
  'darkFelt': 'مخمل داكن كلاسيكي',
  'lightWood': 'خشب مصقول فاتح',
  'midnightSapphire': 'ياقوت منتصف الليل',
  'crimsonClay': 'طين قرمزي غني',
  'close': 'إغلاق',
  'empty': 'مكان فارغ',
  'matchOver': 'انتهت المباراة كاملة',
  'youWinTheMatch': 'تهانينا الحارة! لقد فزت بالمباراة وتصدرت الطاولة!',
  'newMatchSameSetup': 'إعادة اللعب (بنفس القوانين)',
  'wonByFifty': 'انتهت الجولة بإعلان حريق (خمسين) ناجح.',
  'wonByFinish': 'انتهت الجولة بإنهاء لاعب لكافة أوراقه (خروج).',
  'returnToMenu': 'العودة للقائمة الرئيسية',
  'leaveMatchTitle': 'مغادرة الطاولة؟',
  'leaveMatchBody': 'تم حفظ مباراتك — يمكنك استئنافها من القائمة.',
  'giveUpFiftyTitle': 'التخلي عن الخمسين؟',
  'giveUpFiftyBodyTable':
      'أعد الورقة التي أخذتها لتتخلى عن هذه الخمسين. ستأخذ +17 وتخرج من هذه الجولة.',
  'giveUpFiftyBodyPenalty':
      'أعد الورقة التي أخذتها لتتخلى عن هذه الخمسين. ستُحسب عليك نقاط عقوبة الإعلان الخاطئ.',
  'giveUpFiftyConfirm': 'تخلَّ عنها',
  'keepTrying': 'متابعة المحاولة',
  'eliminated': 'خرج من المباراة',
  'nextNow': 'الانتقال للخطوة التالية',
  'menu': 'تصفح القائمة',
  'couldNotSaveTable': 'تعذر حفظ الطاولة. يمكنك متابعة اللعب.',
  'couldNotDiscardSave': 'تعذر تأكيد حذف الحفظ الحالي. أعد المحاولة.',
  'archiveRecoveryRequired':
      'لم يتم حفظ مباراتك السابقة في السجل بعد. أعد المحاولة قبل بدء مباراة جديدة.',
  'archiveSaveFailed':
      'انتهت المباراة، لكن تعذر حفظها في السجل. أعد المحاولة قبل بدء مباراة أخرى.',
  'discardDamagedSave': 'حذف الحفظ التالف؟',
  'discardDamagedSaveWarning':
      'تعذر قراءة الحفظ الحالي. لا يمكن التراجع عن حذفه. لن تُحذف المباريات المحفوظة في السجل.',
  'historyPlacementUnknown': 'الترتيب غير معروف',
  'reportTableIssue': 'الإبلاغ عن مشكلة في الطاولة',
  'exportMatchReport': 'تصدير تقرير المباراة',
  'matchReportShareReady': 'تم تجميع بيانات وسجل تقدم المباراة بنجاح.',
  'matchReportCopyFallback':
      'مشاركة الملف غير متاحة هنا. هل تريد نسخ نص التقرير بدلاً من ذلك؟',
  'copyReport': 'نسخ التقرير',
  'matchReportCopied': 'تم نسخ تقرير حالة المباراة إلى الحافظة بنجاح.',
  'matchReportCopyFailed': 'فشل نسخ نص البيانات.',
  'matchReportConfirmTitle': 'الإبلاغ عن هذه الطاولة',
  'matchReportConfirmBody':
      'يتضمن التقرير حالة اللعبة الحالية وبيانات التشخيص حتى يمكن إعادة إنتاج ما حدث على هذه الطاولة. لا يتضمن اسمك ولا إعداداتك ولا أي معلومات شخصية.',
  'shareReport': 'إرسال حزمة تقرير الأخطاء',
  'matchReportGenerationFailed': 'فشل التقاط حالة مسار تشغيل اللعبة الحالية.',
  'cpuEast': 'الكمبيوتر (شرق)',
  'cpuNorth': 'الكمبيوتر (شمال)',
  'cpuWest': 'الكمبيوتر (غرب)',
  'joker': 'جوكر',
  'chooseJokerIdentity': 'تحديد هوية وورقة الجوكر المنزل',
  'unassignedJoker': 'جوكر حر غير محدد',
  'unassignedJokerGuided': 'جوكر بحاجة إلى تحديد هويته حسب سياق المجموعة.',
  'onboardingSkip': 'تخطي الشرح',
  'onboardingNext': 'التالي',
  'onboardingDone': 'تم',
  'onboardingStartPractice': 'دخول وضع التدريب',
  'onboardingStartPlaying': 'دخول الطاولة الرئيسية',
  'onboardingWelcomeTitle': 'مرحباً بك في طاولة حريق',
  'onboardingWelcomeBody':
      'الحريق الكلاسيكي لعبة ورق لأربعة لاعبين، ويدور اللعب عكس عقارب الساعة. كوّن المجموعات، وافتتح بالقيمة المطلوبة، وكن أول من ينهي أوراقه. آخر لاعب يبقى تحت 31 نقطة يفوز بالمباراة.',
  'onboardingTurnTitle': 'إيقاع وتتابع الدور',
  'onboardingTurnBody':
      'اسحب من كومة السحب أو خذ آخر رمية، وأنزل المجموعات والتغطيات متى استطعت، ثم أنهِ دورك برمي ورقة. الافتتاح والتغطية والجوكر والخمسين تزيد التحدي، ولكل منها تدريب قصير خاص.',
  'onboardingLearnTitle': 'تعلّم بطريقتك',
  'onboardingLearnBody':
      'التدريب الموجه يعلّمك آلية واحدة في كل مرة عبر أيدٍ قصيرة يمكنك إعادتها، منفصلة عن المباريات الحقيقية. أما المدرب المباشر فيعطيك تلميحات مختصرة أثناء اللعب الفعلي على مستوى صرامة "تدريب".',
  'onboardingReadyTitle': 'جاهز متى شئت',
  'onboardingReadyBody':
      'ابدأ بالتدريب الموجه، أو انتقل مباشرة إلى الطاولة. يمكنك إعادة هذه المقدمة في أي وقت من "القوانين والتعليم".',
  'practiceTitle': 'التدريب الموجه',
  'practiceIntro':
      'أيادٍ قصيرة، آلية واحدة لكل منها، وتنتهي لحظة إتقانك للحركة. تخطَّ ما تعرفه وأعد ما نسيته — هذه القائمة لا تعيق اللعب العادي أبدا.',
  'practiceReplayIntro': 'إعادة المقدمة',
  'practiceStatusNotStarted': 'متاح للبدء',
  'practiceStatusSkipped': 'تم تخطيه',
  'practiceStatusCompleted': 'تم الإتقان ✓',
  'practiceStart': 'بدء الدرس',
  'practiceReplay': 'إعادة الدرس للمراجعة',
  'practiceSkip': 'تحديد كـ "تم تخطيه"',
  'practiceUnskip': 'إعادة إلى قائمة الدروس',
  'practiceComingSoon': 'جاري إعداد مواقف ودروس تدريبية إضافية.',
  'practiceFollowStep':
      'برجاء تنفيذ الحركة المحددة المطلوبة منك في خطوة الدرس التعليمي الحالية.',
  'practiceNextLesson': 'الانتقال إلى الدرس التالي',
  'practicePackFundamentalsTitle': '1. القواعد والأساسيات التقنية',
  'practicePackCoreTitle': '2. آليات وطرق اللعب الجوهرية',
  'practicePackTableTitle': '3. آليات الطاولة',
  'practicePackFinishTitle': '4. الإنهاء والخمسين',
  'practicePackTableStrictnessTitle': '5. مستويات الصرامة والعقوبات الجزائية',
  'practiceProgress': 'أتقنت {completed} من أصل {total} دروس',
  'practiceCardValuesTitle': 'قيم وحساب أوراق اللعب',
  'practiceCardValuesSummary':
      'الأوراق المصورة والآس بـ 10 نقاط، والأوراق الرقمية بقيمة رقمها.',
  'practiceMeldShapesTitle': 'المجموعات القانونية الصحيحة',
  'practiceMeldShapesSummary':
      'تعلم الفرق بين تجميع الأوراق المتشابهة في الرتبة، وتشكيل المتواليات (السلاسل) من نفس الفئة.',
  'practiceTheAceTitle': 'سلوك وطبيعة ورقة الآس',
  'practiceTheAceSummary':
      'احترف القواعد الاستثنائية للآس عندما يأتي في بداية السلسلة أو نهايتها والتغير التلقائي لقيمته.',
  'practiceTurnRhythmTitle': 'إيقاع وخطوات الدور الصحيحة',
  'practiceTurnRhythmSummary':
      'تدرب على التتابع الأساسي السليم: اسحب ورقة أولاً، فكر في حركاتك، ثم اختر رميتك بدقة.',
  'practiceFirstMeldTitle': 'نزولك الأول على الطاولة',
  'practiceFirstMeldSummary':
      'تعلم كيفية اختيار الأوراق وتثبيت أول مجموعة لك على سطح طاولة اللعب بشكل صحيح.',
  'practiceDiscardOpeningTitle': 'النزول عبر ورقة الساحة',
  'practiceDiscardOpeningSummary':
      'اكتشف كيف يمكن لاقتناص ورقة مناسبة رماها خصمك أن يفتح لك الطاولة ويحقق لك شرط النزول فوراً.',
  'practiceBaitDiscardTitle': 'رمية الطُعم',
  'practiceBaitDiscardSummary': 'ليست كل رمية تبدو مفيدة تستحق الأخذ.',
  'practicePendingDiscardTitle': 'قانون ورقة الرمي المعلقة',
  'practicePendingDiscardSummary':
      'افهم القيود الصارمة التي تفرض على يدك في نفس الدور فور قيامك بسحب ورقة مكشوفة من ساحة الرمي.',
  'practiceOpeningTitle': 'حاجز الـ 51 نقطة للنزول',
  'practiceOpeningSummary':
      'احسب مجموع قيم أوراقك عبر مجاميع متعددة لتضمن تجاوز الحد الأدنى المطلوب لفتح الطاولة.',
  'practiceBenchmarkTitle': 'ضغط حد الافتتاح',
  'practiceBenchmarkSummary':
      'الافتتاح الأول العالي يرفع الحد الذي يجب أن يبلغه الآخرون.',
  'practiceSequenceCoverTitle': 'تغطية وتمديد المتواليات',
  'practiceSequenceCoverSummary':
      'تعلم الطريقة الصحيحة لتركيب أوراق فردية متوالية من يدك على سلاسل منزلة بالفعل في الطاولة.',
  'practiceSetCoverTitle': 'تغطية وتمديد المجموعات المتشابهة',
  'practiceSetCoverSummary':
      'تعلم كيفية تركيب أوراق من نفس الرقم لتوسيع المجموعات المتشابهة الموجودة على سطح اللعب.',
  'practiceCoverDiscardTitle': 'شرط وقيود رمي أوراق التركيب',
  'practiceCoverDiscardSummary':
      'افهم لماذا تمنعك القوانين تماماً من رمي ورقة في الساحة إذا كانت تصلح للتركيب على الطاولة.',
  'practiceJokerIdentityTitle': 'إعلان هوية الجوكر',
  'practiceJokerIdentitySummary':
      'تحديد الرتبة والنوع الدقيق الذي سيمثله الجوكر بدقة لحظة نزوله إلى ساحة اللعب.',
  'practiceJokerReplacementTitle': 'استبدال واسترجاع الجوكر',
  'practiceJokerReplacementSummary':
      'أنزل الورقة الحقيقية مكان جوكر مقلد على الطاولة لتستعيده وتضمه إلى يدك مجدداً.',
  'practiceFinalDiscardTitle': 'قيد ورقة الرمية الأخيرة',
  'practiceFinalDiscardSummary':
      'تأكد من سبب اشتراط وجود ورقة زائدة مخصصة للرمي في الساحة لإعلان إنهاء يدك بشكل قانوني.',
  'practiceNormalFinishTitle': 'الإنهاء العادي للجولة',
  'practiceNormalFinishSummary':
      'أفرغ يدك بالكامل وراجع كيف تتحول أوراق خصومك المحبوسة إلى نقاط خسارة تسجل عليهم.',
  'practicePerfectHandTitle': 'الإنهاء باليد المثالية (بدون نزول)',
  'practicePerfectHandSummary':
      'إنزال يدك بالكامل كقطع مجاميع مترابطة في دور واحد لتفوز بالجولة وتتجاوز شرط الـ 51 تماماً.',
  'practiceJokerOutTitle': 'استثناء ختام الجولة بالجوكر',
  'practiceJokerOutSummary':
      'تعرف على الشروط الصارمة والمحددة التي تسمح لك برمي الجوكر كورقة أخيرة لإنهاء يدك.',
  'practiceFiftyClaimTitle': 'توقيت واقتناص الحريق (خمسين)',
  'practiceFiftyClaimSummary':
      'التقط رمية الخصم المناسبة وأعلن حريق فوراً قبل انقضاء العداد التنازلي للمهلة.',
  'practiceFiftyScoringTitle': 'توزيع نقاط إعلان الحريق',
  'practiceFiftyScoringSummary':
      'راجع التحول الضخم والممتاز في جدول الترتيب الذي يحدثه إعلان حريق (خمسين) ناجح.',
  'practiceStrictnessTitle': 'الفروقات بين مستويات القوانين',
  'practiceStrictnessSummary':
      'دراسة الاختلافات الهيكلية وآلية الاحتساب بين أوضاع: التدريب، القياسي، الصارم، والطاولة.',
  'practiceStrictPenaltyTitle': 'الوضع الصارم: الخطأ مدفوع النقاط',
  'practiceStrictPenaltySummary':
      'جرب بنفسك كيف يسمح لك الوضع الصارم بارتكاب حركة خاطئة لكنه يضيف إليك +3 نقاط جزائية فوراً.',
  'practiceTablePenaltyTitle': 'وضع الطاولة: الاستبعاد المباشر',
  'practiceTablePenaltySummary':
      'شاهد العواقب الوخيمة لقوانين الجلسة الشديدة التي تعاقبك بـ +17 نقطة وتطرد يدك من الجولة الحالية.',
  'practiceCardValuesPanelTitle': 'دليل حساب قيم الأوراق والنقاط',
  'practiceCardValuesIntro':
      'الافتتاح (النزول الأول) يجمع قيم الأوراق، وهذه قيمة كل ورقة. أما نقاط نهاية الجولة فتُحسب بعدد الأوراق الباقية في يدك، لا بقيمها.',
  'practiceCardValuesNumberHeading': 'الأوراق الرقمية (من 2 إلى 10)',
  'practiceCardValuesNumberLine':
      'تحسب الأوراق الرقمية بنفس القيمة المكتوبة عليها تماماً. على سبيل المثال، ورقة الـ 7 تساوي 7 نقاط في الحساب.',
  'practiceCardValuesFaceHeading':
      'الآس والأوراق المصورة (الولد، الملكة، الملك)',
  'practiceCardValuesFaceLine':
      'الآس وكل الأوراق المصورة (الولد، الملكة، الملك) تحسب بـ 10 نقاط لكل ورقة منها.',
  'practiceCardValuesOutro': 'فثلاثة ملوك تساوي 30، والستة تساوي 6.',
  'practiceCardValue2': '= 2 نقطة',
  'practiceCardValue5': '= 5 نقاط',
  'practiceCardValue9': '= 9 نقاط',
  'practiceCardValue10Each': '= 10 نقاط لكل ورقة',
  'practiceMeldShapesPanelTitle': 'هيكل المجموعات القانونية الصحيحة',
  'practiceMeldShapesIntro': 'المجموعة هي ثلاث أوراق أو أكثر في أحد شكلين.',
  'practiceMeldShapesSetHeading': 'المجموعات المتشابهة (مجموعة الرتبة)',
  'practiceMeldShapesSetLine':
      'تتكون من ثلاث أو أربع أوراق تحمل نفس الرقم أو الرتبة تماماً، بشرط أن تكون من أنواع (فئات) مختلفة. مثال: ثلاثة تسعات مختلفة الأنواع تشكّل مجموعة متشابهة صحيحة.',
  'practiceMeldShapesRunHeading': 'المتواليات / السلاسل (سلسلة الفئة)',
  'practiceMeldShapesRunLine':
      'تتكون من ثلاث أوراق أو أكثر متتالية في الترتيب الرقمي وتنتمي كلها لنفس النوع (نفس الفئة). مثال: 4 و5 و6 من فئة القلوب تشكّل متوالية صحيحة.',
  'practiceMeldShapesOutro':
      'المجموعة المتشابهة لا تكرر نوعاً، والمتوالية من نوع واحد وأوراقها متتابعة.',
  'practiceMeldShapesSetCaption':
      'مجموعة متشابهة صحيحة: نفس الرقم، فئات مختلفة',
  'practiceMeldShapesRunCaption':
      'متوالية (سلسلة) صحيحة: أرقام متتالية، نفس الفئة تماماً',
  'practiceTheAcePanelTitle': 'القواعد الخاصة لورقة الآس (الواحد)',
  'practiceTheAceIntro':
      'الآس أصعب الأوراق في تحديد قيمتها، وفي السلسلة يُلعب بطريقتين.',
  'practiceTheAceHighHeading': 'الآس في السلسلة المرتفعة',
  'practiceTheAceHighLine':
      'بعد الملك: ولد، ملكة، ملك، آس من السباتي. تُحسب قيمة الآس 10، فتساوي هذه السلسلة 40.',
  'practiceTheAceLowHeading': 'الآس في السلسلة المنخفضة',
  'practiceTheAceLowLine':
      'قبل الاثنين: آس، 2، 3، 4 من البستوني. تبقى قيمة الآس 10، فتساوي هذه السلسلة 19.',
  'practiceTheAceFlipHeading': 'قاعدة الهبوط التلقائي لقيمة الآس',
  'practiceTheAceFlipLine':
      'لكن إذا بلغت السلسلة المنخفضة الخمسة عند إنزالها، تهبط قيمة الآس إلى 1. فالسلسلة (آس، 2، 3، 4، 5) من البستوني تساوي 15 لا 24.',
  'practiceTheAceOutro':
      'يُحسم هذا عند إنزال السلسلة. إضافة خمسة لاحقاً إلى سلسلة موجودة على الطاولة لا تغيّر قيمة الآس.',
  'practiceTheAceHighCaption': 'الآس مرتفع (10 نقاط) ← مجموع نقاط السلسلة: 40',
  'practiceTheAceLowCaption': 'الآس منخفض (10 نقاط) ← مجموع نقاط السلسلة: 19',
  'practiceTheAceFlipCaption':
      'وصلت السلسلة للرقم 5 ← هبط الآس لـ (1 نقطة) ← مجموع نقاط السلسلة: 15',
  'helpLearningTitle': 'جديد على لعبة الحريق؟',
  'helpLearningBody':
      'تعلم أصول اللعبة التكتيكية عبر جولات تدريبية موجهة وقصيرة، أو أعد تشغيل العرض التعريفي الأول.',
  'practiceLessonCompleteTitle': 'تم إتقان الدرس بنجاح!',
  'practiceLessonCompleteBody':
      'عمل ممتاز ومتقن! لقد قمت بتنفيذ الحركات المطلوبة بدقة وأثبتَّ فهمك الكامل لهذا المفهوم التكتيكي.',
  'practiceBackToList': 'العودة لقائمة الدروس',
  'practiceReplayLesson': 'مراجعة وإعادة الدرس',
  'practiceStepLabel': 'الخطوة {step} من أصل {total}',
  'practiceTurnRhythmStep1':
      'يبدأ دورك دائماً بالسحب: اضغط أو اسحب الورقة المقلوبة العليا من كومة السحب لتدخلها إلى يدك.',
  'practiceTurnRhythmStep1Done':
      'تم سحب الورقة بنجاح وانضمت إلى بقية أوراقك في اليد.',
  'practiceTurnRhythmStep2':
      'الآن لإنهاء دورك، يجب عليك رمي ورقة واحدة. اختر ورقة زائدة لا تحتاجها وقم بسحبها إلى ساحة الرمي.',
  'practiceTurnRhythmStep2Hint':
      'اسحب ورقة من يدك وألقِها داخل منطقة الرمي المكشوفة.',
  'practiceFirstMeldStep2':
      'ثلاث أوراق أو أكثر من رتبة واحدة، أو متتالية من نوع واحد، تصنع مجموعة. أوراق القلوب لديك جاهزة: من التسعة إلى الآس سلسلة واحدة بقيمة 59، فوق شرط الافتتاح 51. أنزلها.',
  'practiceFirstMeldStep2Hint':
      'اضغط على أوراق القلوب الست كلها، ثم على زر المجموعة الذهبي. أي ورقة زائدة تفسد المجموعة، وزر "تراجع" يعيد ما أنزلته إلى يدك.',
  'practiceFirstMeldStep2Done': 'افتتحت بقيمة 59 في حركة واحدة.',
  'practiceFirstMeldStep2Hold':
      'نزلت المجموعة، لكن سلسلة القلوب الكاملة بأوراقها الست هي وحدها التي تبلغ 51. استرجعها بزر "تراجع"، ثم أنزل الست كلها.',
  'practiceFirstMeldStep3':
      'أنهِ دورك الحالي باختيار ورقة غير ضرورية وسحبها لساحة الرمي.',
  'practiceDiscardOpeningStep1':
      'ملكاتك الثلاث جاهزة بقيمة 30، ومعك ثمانيتان تكملهما الثمانية التي رماها لاعب الغرب. المجموع 54، فوق شرط الافتتاح 51. اضغط على ساحة الرمي لتأخذها.',
  'practiceDiscardOpeningStep1Done':
      'الثمانية الآن معلقة: يجب أن تستخدم الورقة المأخوذة في هذا الدور.',
  'practiceDiscardOpeningStep2':
      'يجب استخدام الثمانية المأخوذة قبل نهاية دورك: أنزل الثمانيات الثلاث.',
  'practiceDiscardOpeningStep2Hint':
      'اضغط على الثمانيات الثلاث، ثم على زر المجموعة الذهبي.',
  'practiceDiscardOpeningStep2Done':
      'على الطاولة 24 حتى الآن، والملكات سترفعها فوق 51.',
  'practiceDiscardOpeningStep3':
      'الآن أنزل الملكات الثلاث: 24 + 30 = 54، ويكتمل الافتتاح.',
  'practiceDiscardOpeningStep3Done': 'افتتحت بقيمة 54: مجموعتان في دور واحد.',
  'practiceDiscardOpeningStep4': 'أنهِ دورك برمي ورقة.',
  'practiceBaitStep1':
      'سبعة لاعب الغرب تناسب السبعتين في يدك، لكن ثلاث سبعات تساوي 21 فقط، بعيداً عن 51 المطلوبة للافتتاح. اتركها واسحب من كومة السحب.',
  'practiceBaitStep1Done': 'قرار سليم. بقي الطُعم في ساحة الرمي.',
  'practiceBaitStep2': 'الصبر مكسب: أنهِ دورك برمي ورقة.',
  'practiceOpeningStep1':
      'لا توجد هنا مجموعة تبلغ 51 وحدها، لكن يمكنك جمع أكثر من مجموعة في الدور نفسه. ابدأ بالملوك الثلاثة، ولاحظ أن 30 لا تكفي وحدها.',
  'practiceOpeningStep1Hint':
      'اضغط على الملوك الثلاثة، ثم على زر المجموعة الذهبي. أخطأت؟ زر "تراجع" يعيدها إلى يدك.',
  'practiceOpeningStep1Done':
      'على الطاولة 30. تبقى مجموعاتك عليها حتى تبلغ 51.',
  'practiceOpeningStep2': 'أضف الأولاد الثلاثة ليتجاوز المجموع 51.',
  'practiceOpeningStep2Done': 'افتتحت بقيمة 60! الطاولة لك الآن.',
  'practiceOpeningStep3': 'أكمل الافتتاح: أنهِ دورك برمي ورقة.',
  'practicePendingStep1':
      'لقد افتتحت من قبل، وسلسلتك وسبعاتك على الطاولة. أربعة لاعب الغرب تناسب الأربعتين في يدك: اضغط على ساحة الرمي وانظر بماذا يلزمك أخذها.',
  'practicePendingStep1Done':
      'الأربعة الآن معلقة. يجب أن تنزل على الطاولة في هذا الدور، أو تعود إلى ساحة الرمي.',
  'practicePendingStep2':
      'وهذا هو المخرج: ما دامت الورقة المعلقة لم تنزل على الطاولة، فالضغط على ساحة الرمي يعيدها.',
  'practicePendingStep2Hint':
      'كان يمكنك إنزالها بدلاً من ذلك. الورقة المأخوذة يجب أن تُستخدم في مجموعة أو تغطية قبل نهاية دورك.',
  'practicePendingStep2Done':
      'عادت الورقة بلا ضرر، لكن لا فرصة ثانية: الورقة المعادة لا تؤخذ مجدداً في الدور نفسه.',
  'practicePendingStep3':
      'لم تعد الأربعة متاحة لك، فيعود الدور إلى بدايته: اسحب من كومة السحب.',
  'practicePendingStep4':
      'والآن حرية ما بعد الافتتاح: أي قيمة تكفي لإنزال مجموعة. أنزل الاثنينات الثلاث؛ ست نقاط، وحركة قانونية تماماً.',
  'practicePendingStep4Hint':
      'اضغط على الاثنينات الثلاث، ثم على زر المجموعة الذهبي.',
  'practicePendingStep4Done': 'نزلت بقيمة 6. القيمة لا تهم إلا قبل الافتتاح.',
  'practiceBenchmarkStep1':
      'افتتح لاعب الغرب بقوة: على الطاولة 75، فأصبح حد الافتتاح 75 بدلاً من 51. ابدأ دورك بالسحب.',
  'practiceBenchmarkStep2':
      'أوراق القلوب في يدك تصنع سلسلة حقيقية بقيمة 54. أنزلها وراقب رد الطاولة.',
  'practiceBenchmarkStep2Hint':
      'اضغط على أوراق القلوب الست، ثم على زر المجموعة الذهبي.',
  'practiceBenchmarkStep2Done':
      'على الطاولة 54: فوق 51 القديمة وتحت 75 التي بلغها لاعب الغرب. تبقى السلسلة على الطاولة لكنها لا تفتتح.',
  'practiceBenchmarkStep3':
      'المجموعات تحت الحد تبقى عالقة ولا يكتمل بها الافتتاح. استرجع السلسلة إلى يدك وابنِ عليها لاحقاً.',
  'practiceBenchmarkStep3Hint':
      'اضغط على زر "تراجع"، أو على السلسلة نفسها على الطاولة، لاسترجاعها.',
  'practiceBenchmarkStep3Done':
      'عادت السلسلة إلى يدك ولم تخسر شيئاً. ما تنزله لا يلزمك قبل أن يكتمل الافتتاح.',
  'practiceBenchmarkStep4':
      'أنهِ دورك برمي ورقة. تحتفظ السلسلة بقيمتها لدور لاحق تبلغ فيه 75.',
  'practiceSeqCoverStep1':
      'التغطيات تتراكم: سلسلة لاعب الغرب تنتهي عند العشرة، ومعك الولد والملكة. مدّدها بالورقتين.',
  'practiceSeqCoverStep1Hint':
      'اسحب ولد الديناري إلى سلسلة الديناري عند لاعب الغرب، ثم ملكة الديناري. أو حدد الورقتين معاً واضغط على السلسلة.',
  'practiceSeqCoverStep1Done':
      'تغطيتان متراكمتان: تمتد السلسلة الآن من الثمانية إلى الملكة.',
  'practiceSeqCoverStep1Hold':
      'نزلت ورقة، والسلسلة تصل الآن إلى الولد. الملكة تليه مباشرة: أضفها أيضاً.',
  'practiceSeqCoverStep2':
      'في الدور نفسه، مجموعة أخرى: ثمانيات لاعب الغرب ينقصها الديناري، ومعك ثمانية الديناري من الرزمة الثانية. أكمل المجموعة.',
  'practiceSeqCoverStep2Hint':
      'اسحب ثمانية الديناري إلى ثمانيات لاعب الغرب، أو حددها واضغط على المجموعة.',
  'practiceSeqCoverStep2Done':
      'ثلاث تغطيات على مجموعتين في دور واحد. كل ورقة تنزلها هكذا تنقص ما يُحسب عليك.',
  'practiceSetCoverStep1':
      'بعد أن تفتتح، يمكنك أن تضيف إلى أي مجموعة على الطاولة، وهذه هي التغطية. ملوك لاعب الغرب ينقصهم ملك السباتي، وهو معك.',
  'practiceSetCoverStep1Hint':
      'اسحب ملك السباتي إلى ملوك لاعب الغرب، أو حدده واضغط على المجموعة.',
  'practiceSetCoverStep1Done':
      'تمت التغطية. أربعة أنواع تصنع مجموعة مكتملة، ولا يمكن إضافة شيء إليها.',
  'practiceCoverFinishStep': 'أنهِ دورك برمي ورقة.',
  'practiceCoverBlockStep1':
      'عشرة القلوب في يدك تكمل عشرات لاعب الغرب، لكنك لم تفتتح بعد لتنزلها، وورقة التغطية لا تُرمى. إنها عالقة: ارمِ ورقة أخرى.',
  'practiceCoverBlockStep1Hint':
      'جرّب: اسحب عشرة القلوب إلى ساحة الرمي أو إلى العشرات، وسترفضها الطاولة في الحالتين. ثم ارمِ أي ورقة أخرى.',
  'practiceJokerIdentityStep1':
      'الجوكر هو الورقة التي تعلنها، مرة واحدة فقط. أنزل السبعتين مع الجوكر واختر الورقة التي يمثلها.',
  'practiceJokerIdentityStep1Hint':
      'اضغط على السبعتين والجوكر، ثم على زر المجموعة الذهبي. ستظهر نافذة تسألك عن هوية الجوكر، وأي من السبعتين الناقصتين تصلح.',
  'practiceJokerIdentityStep1Done':
      'تم الإعلان. الجوكر الآن هو تلك الورقة بالضبط، حتى يستبدله أحد.',
  'practiceJokerReplaceStep1':
      'جوكر لاعب الغرب يمثل سبعة الديناري، والورقة الحقيقية في يدك. استبدله بها، فينتقل الجوكر إلى يدك.',
  'practiceJokerReplaceStep1Hint':
      'اسحب سبعة الديناري إلى سبعات لاعب الغرب، أو حددها واضغط على المجموعة. لا يُقبل في الاستبدال إلا الورقة التي يمثلها الجوكر بالضبط.',
  'practiceJokerReplaceStep1Done':
      'استرجعت الجوكر. انظر إلى أوراق القلوب في يدك: لا ينقص بين الثمانية والعشرة إلا التسعة.',
  'practiceJokerReplaceStep2':
      'القرار لك: أنزل ثمانية القلوب وعشرة القلوب مع الجوكر بدلاً من التسعة، أو احتفظ بالجوكر لوقت لاحق. في الحالتين لا يُرمى الجوكر أثناء الجولة، فأنهِ دورك برمي ورقة عادية.',
  'practiceJokerReplaceStep2Hint':
      'اضغط على ثمانية القلوب وعشرة القلوب والجوكر، ثم على زر المجموعة الذهبي. أو اسحب ورقة عادية إلى ساحة الرمي مباشرة.',
  'practiceJokerReplaceStep2Hold':
      'نزلت السلسلة، والجوكر الآن تسعة القلوب. أنهِ دورك برمي ورقة.',
  'practiceFinalDiscardStep1':
      'بقيت لك حركة واحدة على النهاية، لكن لا أحد يفوز بإنزال كل أوراقه. أنزل التسعات الثلاث.',
  'practiceFinalDiscardStep1Hint':
      'اضغط على التسعات الثلاث، ثم على زر المجموعة الذهبي.',
  'practiceFinalDiscardStep1Done':
      'بقيت ورقة واحدة، وهذا بالضبط ما يحتاجه الإنهاء.',
  'practiceFinalDiscardStep2':
      'الإنهاء يكون دائماً برمية: ارمِ خمسة البستوني لتنهي الجولة.',
  'practiceFinalDiscardCompletion':
      'فزت بالجولة. لا يمكنك أن تنزل كل أوراقك على الطاولة: الورقة الأخيرة تخرج من يدك رميةً دائماً.',
  'practiceNormalFinishStep1':
      'مجموعتان وورقة زائدة: هذه اليد جاهزة للإنهاء. أنزل الملكات الثلاث.',
  'practiceNormalFinishStep1Done':
      'نزلت الملكات. سلسلة القلوب ستفرغ يدك إلا من ورقة واحدة.',
  'practiceNormalFinishStep2':
      'الآن سلسلة القلوب: أنزل أوراقها الخمس دفعة واحدة.',
  'practiceNormalFinishStep2Hint':
      'اضغط على أوراق القلوب الخمس، ثم على زر المجموعة الذهبي.',
  'practiceNormalFinishStep3': 'أنهِ الجولة: ارمِ سبعة البستوني.',
  'practiceNormalFinishCompletion':
      'الفائز يأخذ -1، وكل لاعب لم يفتتح يضيف عدد الأوراق الباقية في يده كاملاً: عدد الأوراق لا قيمتها. الإنهاء المبكر يحميك ويكلف خصومك.',
  'practicePerfectHandTwos':
      'كل أوراق يدك مجموعات، لكن مجموعها 47 فقط، أقل من 51 المطلوبة للافتتاح. أنزلها مجموعة بعد مجموعة رغم ذلك: ابدأ بالاثنينات الأربع.',
  'practicePerfectHandTwosHint':
      'اضغط على الاثنينات الأربع، ثم على زر المجموعة الذهبي.',
  'practicePerfectHandTwosDone': 'نزلت الاثنينات: 8 حتى الآن، وما زلت دون 51.',
  'practicePerfectHandThrees': 'أضف الثلاثات الأربع.',
  'practicePerfectHandThreesHint':
      'اضغط على الثلاثات الأربع، ثم على زر المجموعة الذهبي.',
  'practicePerfectHandThreesDone': 'نزلت الثلاثات: 20 الآن، وما زلت دون 51.',
  'practicePerfectHandFours': 'أضف الأربعات الثلاث.',
  'practicePerfectHandFoursHint':
      'اضغط على الأربعات الثلاث، ثم على زر المجموعة الذهبي.',
  'practicePerfectHandFoursDone': 'نزلت الأربعات: 32، وما زال الحد بعيداً.',
  'practicePerfectHandFives': 'أضف الخمسات الثلاث، وهي مجموعتك الأخيرة.',
  'practicePerfectHandFivesHint':
      'اضغط على الخمسات الثلاث، ثم على زر المجموعة الذهبي.',
  'practicePerfectHandFivesDone':
      'نزلت كل المجموعات بمجموع 47. لم تبلغ 51، ومع ذلك لم يبقَ في يدك إلا الملك.',
  'practicePerfectHandStep2':
      'الإنهاء يكون برمية هنا أيضاً: ارمِ الملك لتنهي الجولة.',
  'practicePerfectHandCompletion':
      'فزت بالجولة. أنزلت كل مجموعاتك دون أن تبلغ 51، لكن إنزال كل أوراقك إلا الأخيرة ثم رميها ينهي الجولة دون حاجة إلى شرط الافتتاح. واللاعبون الذين لم يفتتحوا يُحسب عليهم عدد أوراقهم كاملاً.',
  'practiceJokerOutStep1':
      'بقيت لك حركة واحدة على النهاية: ثمانياتك تكمل مجموعة ولا يبقى بعدها إلا الجوكر. أنزل الثمانيات الثلاث.',
  'practiceJokerOutStep1Hint':
      'اضغط على الثمانيات الثلاث، ثم على زر المجموعة الذهبي.',
  'practiceJokerOutStep1Done': 'نزلت الثمانيات، ولم يبقَ في يدك إلا الجوكر.',
  'practiceJokerOutStep2':
      'لا يُرمى الجوكر أثناء اللعب أبداً، لكن هذه رمية الختام، وهي الاستثناء الوحيد. ارمِ الجوكر لتنهي الجولة.',
  'practiceJokerOutStep2Hint':
      'اسحب الجوكر إلى ساحة الرمي. هذه هي المرة الوحيدة التي تقبله فيها.',
  'practiceJokerOutCompletion':
      'فزت بالجولة. لا يُرمى الجوكر ما دامت الجولة مستمرة، لكن يمكن أن يكون رمية الختام. الورقة الأخيرة تخرج من يدك رميةً دائماً.',
  'practiceFiftyClaimStep1':
      'رمى لاعب الغرب ثمانية الديناري للتو. تكتمل بها ثمانياتك، ثم تنزل الاثنينات، وتبقى الملكة للرمية الأخيرة. أعلن الخمسين على هذه الورقة قبل انتهاء المؤقت.',
  'practiceFiftyClaimStep1Hint':
      'اضغط على حلقة اللهب لإعلان الخمسين. الضغط على الورقة نفسها يأخذها أخذاً عادياً فقط. التدريب يوقف العد عند 3 ثوانٍ، أما الطاولة الحقيقية فلا تنتظر.',
  'practiceFiftyClaimStep2':
      'أعلنت الخمسين: الثمانية في يدك والمؤقت اختفى. الآن أثبت الإعلان: أنزل الثمانيات الثلاث.',
  'practiceFiftyClaimStep2Hint':
      'اضغط على الثمانيتين وثمانية الديناري المأخوذة، ثم على زر المجموعة الذهبي. يجب أن تكون الورقة المأخوذة على الطاولة عند نهاية الدور.',
  'practiceFiftyClaimStep2Done':
      'دخلت الورقة المأخوذة في مجموعتها. اكتمل نصف الإثبات.',
  'practiceFiftyClaimStep3': 'واصل الإنزال: أنزل الاثنينات الثلاث.',
  'practiceFiftyClaimStep4': 'أتمّ الخمسين: ارمِ الملكة واكسب الجولة.',
  'practiceFiftyClaimCompletion':
      'أعلنت الخمسين وأثبتّها: أنزلت أوراق الإنهاء بنفسك، والجولة لك.',
  'practiceFiftyScoringStep1':
      'الإعلان نفسه من زاوية أخرى: انظر ماذا تفعل الخمسين بجدول النقاط. أعلن الخمسين على خمسة القلوب التي رماها لاعب الغرب قبل انتهاء المؤقت.',
  'practiceFiftyScoringStep2':
      'أثبت الإعلان: أنزل الخمسات الثلاث، وبينها الورقة المأخوذة.',
  'practiceFiftyScoringStep2Hint':
      'اضغط على الخمستين وخمسة القلوب المأخوذة، ثم على زر المجموعة الذهبي.',
  'practiceFiftyScoringStep3': 'ارمِ الملك، ثم انظر ماذا يحدث في جدول النقاط.',
  'practiceFiftyMissed':
      'انتهت المهلة الزمنية المتاحة لاقتناص الورقة. فاتت فرصة إعلان الحريق للجولة الحالية.',
  'practiceRestartLesson': 'إعادة ضبط وبدء الدرس التعليمي',
  'practiceFiftyScoringCompletion':
      'للخمسين وجهان: تسجل أنت -3، ويضيف لاعب الغرب، الذي رمى الورقة، عدد أوراقه الباقية زائد 3. (الجولة الأولى استثناء: يأخذ الفائز فيها -1.)',
  'practiceTiersIntro':
      'تطبق الجلسات المختلفة قوانين متفاوتة في الصرامة. فهم هذه المستويات وطريقة عمل الحكم ضروري جداً قبل دخول غمار المباريات التنافسية الكبرى.',
  'practiceTiersGotIt': 'فهمت ذلك تماماً',
  'practiceTierCoachingBody':
      'وضع التدريب التفاعلي: يمنع الحركات الخاطئة تماماً، ويمنحك نصائح وإرشادات ذكية ومباشرة في الوقت الفعلي حول سلامة رمياتك وقيم أوراقك.',
  'practiceTierStandardBody':
      'الوضع القياسي: يقوم الحكم الرقمي بحجب ومنع أي حركة غير قانونية أو رمية خاطئة تلقائياً بصمت، مما يضمن سير اللعب بنظافة وبدون تلميحات.',
  'practiceTierStrictBody':
      'الوضع الصارم: يسمح بمرور بعض الأخطاء، ولكنه يضيف فوراً +3 نقاط جزائية إلى رصيدك وتبقى في الجولة. وعليك أن تتذكر ما يمثله كل جوكر.',
  'practiceTierTableBody':
      'قوانين الطاولة (قوانين الجلسة): الوضع الأقسى على الإطلاق. الأخطاء تمر ولكنها تكلفك فوراً عقوبة +17 نقطة جزائية ثقيلة ويتم طرد يدك واستبعادك من بقية الجولة الحالية.',
  'practiceStrictPenaltyStep1':
      'العشرة العالقة نفسها، لكن هذه طاولة صارمة. الوضع القياسي يمنع هذه الرمية، أما الصارم فيسمح بها ويحاسبك عليها. ارمِ عشرة القلوب عمداً وانظر كم تكلف.',
  'practiceStrictPenaltyStep1Hint':
      'اسحب عشرة القلوب إلى ساحة الرمي. ستنزل ثم ترجع إلى يدك ويضاف +3 إلى نقاطك، وبهذه العقوبة ينتهي الدرس.',
  'practiceStrictPenaltyStep1Done':
      'لقد جربتها بنفسك — مرت الرمية الخاطئة، فتم تغريمك بـ +3 نقاط جزائية فوراً وارتدت ورقة الـ 10 إلى يدك مجدداً.',
  'practiceStrictPenaltyCompletion':
      'على الطاولة الصارمة يُسمح برمي ورقة تصلح للطاولة، لكنها تكلف +3 بدلاً من أن تُمنع. عادت الورقة إلى يدك وبقيت النقاط. الوضع القياسي كان سيمنع الرمية، أما الصارم فيجعلك تدفع ثمنها.',
  'practiceTablePenaltyStep1':
      'الرمية نفسها على طاولة أقسى. وضع الطاولة يسمح بها أيضاً: ارمِ عشرة القلوب عمداً وانظر الثمن كاملاً.',
  'practiceTablePenaltyStep1Hint':
      'اسحب عشرة القلوب إلى ساحة الرمي. ستمر الرمية، ويضاف +17 إلى نقاطك، وتخرج من الجولة.',
  'practiceTablePenaltyStep1Done':
      'هذا ما يحدث تماماً — تم تسجيل عقوبة ثقيلة بلغت +17 نقطة جزائية ضدك، وصدر قرار فوري باستبعاد مقعدك وطرد يدك من بقية الجولة الحالية!',
  'practiceTablePenaltyCompletion':
      'في وضع الطاولة تكلف الرمية نفسها +17 وتخرجك من الجولة، وهو أقسى مستوى. تخرج الورقة من يدك نهائياً ولا تلعب في بقية الجولة.',
  'updateAvailableTitle': 'الإصدار {version} متاح الآن',
  'updateInstalledVersion': 'الإصدار المثبّت لديك {version}.',
  'updateDownload': 'تنزيل',
  'updateReleaseNotes': 'ملاحظات الإصدار',
  'updateSkipVersion': 'تخطَّ هذا الإصدار',
  'updateLater': 'لاحقاً',
  'updateCouldNotOpenLink': 'تعذّر فتح الرابط.',
  'updatesSectionTitle': 'التحديثات',
  'updatesSectionDescription': 'كيف يعرف التطبيق بصدور إصدارات جديدة.',
  'updateCheckAutomatically': 'التحقق من التحديثات تلقائياً',
  'updateCheckAutomaticallyDescription':
      'يسأل GitHub عن أحدث إصدار عند فتح التطبيق أو العودة إليه، دون إرسال أي معلومات عنك.',
  'updateAutoCheckOn': 'تحقق تلقائي',
  'updateAutoCheckOff': 'تحقق يدوي فقط',
  'checkForUpdates': 'التحقق من التحديثات',
  'updateChecking': 'جارٍ التحقق…',
  'updateUpToDate': 'لديك أحدث إصدار.',
  'updateCheckFailed': 'تعذّر التحقق. حاول مجدداً عند اتصالك بالإنترنت.',
  'updateStoreManaged': 'تصلك التحديثات عبر Google Play.',
  'updateOpenStore': 'فتح Google Play',
  'updateViewOffer': 'عرض التحديث',
  'updateVersionUnknown': 'غير معروف',
  'updateEarlierReleasesUnlisted': 'الإصدارات الأقدم غير مدرجة هنا.',
  // How a match is won.
  'practiceMatchWinTitle': 'كيف تفوز بالمباراة',
  'practiceMatchWinSummary':
      'من يصل إلى 31 نقطة يخرج، وآخر لاعب يبقى هو الفائز.',
  'practiceMatchWinIntro':
      'المباراة عدة جولات. النقاط تُحسب عليك لا لك، وآخر لاعب يبقى هو الفائز.',
  'practiceMatchWinPointsHeading': 'النقاط',
  'practiceMatchWinPointsLine':
      'في الإنهاء العادي تنقص نقاط الفائز بالجولة نقطة واحدة، وتزيد نقاط كل لاعب آخر نقطة عن كل ورقة بقيت في يده.',
  'practiceMatchWinOutHeading': 'الخروج عند 31',
  'practiceMatchWinOutLine':
      'بعد كل جولة يخرج من المباراة كل من بلغت نقاطه 31 أو أكثر، ويواصل الباقون اللعب. أما إذا خرجت أنت، فتنتهي المباراة بالنسبة إليك.',
  'practiceMatchWinStarterHeading': 'من يبدأ الجولة التالية',
  'practiceMatchWinStarterLine':
      'الفائز بالجولة. ومن يبدأ يأخذ 15 ورقة، ولا يسحب في دوره الأول.',
  'practiceMatchWinDrawHeading': 'إذا نفدت كومة السحب',
  'practiceMatchWinDrawLine':
      'إذا لم تبقَ أوراق للسحب تنتهي الجولة بالتعادل، إلا إذا استطاع اللاعب التالي إنهاء الجولة بآخر ورقة مرمية.',
  'practiceMatchWinDrawAfterLine':
      'التعادل لا يغيّر النقاط، ومن بدأ هذه الجولة يبدأ الجولة التالية أيضًا.',
  'practiceMatchWinOutro':
      'لذلك كلما قلّت أوراق يدك كان ذلك أسلم: إذا أنهى غيرك الجولة أولًا، حُسبت عليك أوراق أقل.',
  // Asking for a reset.
  'practiceRoundResetTitle': 'طلب إعادة التوزيع',
  'practiceRoundResetSummary':
      'وصلتك أوراق مكررة كثيرة؟ يمكن للطاولة أن تصوّت على إعادة التوزيع.',
  'practiceRoundResetIntro':
      'اللعب برزمتين، فقد تصلك الورقة نفسها مرتين. لا تقبل المجموعة المتشابهة الورقتين معاً، فاليد المليئة بالمكرر يصعب الافتتاح بها. بعد التوزيع تنتظر الطاولة قرارك: هل تطلب إعادة التوزيع؟ حتى لو كان غيرك صاحب البداية.',
  'practiceRoundResetPairsHeading': 'أربعة أزواج',
  'practiceRoundResetPairsLine':
      'أربعة أزواج من الأوراق المتطابقة، بالرقم والنوع نفسيهما، تكفي للطلب.',
  'practiceRoundResetJokerHeading': 'ثلاثة أزواج وجوكر',
  'practiceRoundResetJokerLine':
      'تكفي ثلاثة أزواج إذا كان معك جوكر. أما زوجان وجوكران فلا يكفيان.',
  'practiceRoundResetVoteHeading': 'التصويت',
  'practiceRoundResetVoteLine':
      'يصوّت كل لاعب آخر. تُقبل إعادة التوزيع إذا وافق نصفهم على الأقل: 2 من 3 على طاولة كاملة.',
  'practiceRoundResetAfterHeading': 'ماذا يحدث بعد ذلك',
  'practiceRoundResetAfterLine':
      'إذا قُبل الطلب يأخذ الجميع أوراقاً جديدة، وتبقى النقاط والجولة وصاحب البداية كما هي.',
  'practiceRoundResetRefusedLine':
      'إذا رُفض الطلب تلعب باليد التي معك، ولا يمكنك الطلب مرة أخرى في هذه الجولة.',
  'practiceRoundResetOutro':
      'يمكن للخصوم أن يطلبوا أيضاً. وافق إذا كانت يدك ضعيفة، وارفض إذا كانت قوية.',
  'roundResetOfferTitle': 'أوراق مكررة كثيرة',
  'roundResetOfferBody':
      'يمكنك أن تطلب إعادة التوزيع. يجب أن يوافق نصف اللاعبين الآخرين على الأقل.',
  'roundResetAsk': 'طلب إعادة التوزيع',
  'roundResetKeep': 'الاحتفاظ بيدي',
  'roundResetYouAsked': 'طلبك: إعادة التوزيع',
  'roundResetVoteBody':
      'في تلك اليد أوراق مكررة كثيرة. هل توافق على إعادة التوزيع؟',
  'roundResetAgree': 'موافقة',
  'roundResetRefuse': 'رفض',
  'roundResetPassed': 'تمت الموافقة. نوزّع من جديد.',
  'roundResetRefused': 'رُفض الطلب. نواصل اللعب.',
  // Keep a cover for a Fifty.
  'practiceFiftyCoverTitle': 'احتفظ بتغطية للخمسين',
  'practiceFiftyCoverSummary':
      'ورقتان تكفيان للخمسين إذا كانت إحداهما تغطية احتفظت بها.',
  'practiceFiftyCoverStep1':
      'في يدك ورقتان: تسعة السباتي وأربعة القلوب. تصلح التسعة تغطيةً لسلسلتك ستة وسبعة وثمانية السباتي، لكنك احتفظت بها. رمى لاعب الغرب الآن عشرة السباتي: طالِب بالخمسين قبل انتهاء الوقت.',
  'practiceFiftyCoverStep2':
      'عشرة السباتي لا تناسب سلسلتك بعد. ضع تسعة السباتي على السلسلة أولًا.',
  'practiceFiftyCoverStep2Hint':
      'اسحب تسعة السباتي إلى سلسلتك ستة وسبعة وثمانية السباتي.',
  'practiceFiftyCoverStep2Done':
      'صارت سلسلتك تنتهي بتسعة السباتي، فأصبحت العشرة مناسبة لها.',
  'practiceFiftyCoverStep3':
      'الآن ضع عشرة السباتي التي طالبت بها على السلسلة نفسها.',
  'practiceFiftyCoverStep3Hint': 'اسحب عشرة السباتي إلى سلسلة السباتي.',
  'practiceFiftyCoverStep4': 'ارمِ أربعة القلوب لتنهي الجولة.',
  'practiceFiftyCoverStep4Hint': 'اسحب أربعة القلوب إلى ساحة الرمي.',
  'practiceFiftyCoverCompletion':
      'خمسين من ورقتين فقط. لو وضعت تسعة السباتي من قبل، لصارت العشرة تغطية، والتغطية لا يجوز رميها. لكن انتبه: إذا أنهى غيرك الجولة أولًا، فالورقة التي احتفظت بها تُحسب عليك.',
};
