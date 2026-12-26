part of 'game_table_screen.dart';

/// Match-report export from the pause overlay (an in-progress match) and the
/// match-over overlay (a completed one).
extension _MatchReportExport on _GameTableScreenState {
  static const _exporter = MatchReportExporter();

  // Both exports hold on to the match they were asked about: a rematch can
  // replace the controller and recorder while the export waits.

  Future<void> _exportActiveMatchReport() {
    final controller = _controller;
    final recorder = _recorder;
    return _exportMatchReport(
      (app, generatedAt) => ClassicHareegMatchReport.active(
        app: app,
        platform: currentMatchReportPlatform(),
        generatedAt: generatedAt,
        // The recorder runs on across rounds, so while the match is the same
        // the board has to be the one it has reached.
        snapshot: (identical(recorder, _recorder) ? _controller : controller)
            .toPositionSnapshot(savedAt: generatedAt),
        diagnostics: recorder?.diagnostics,
        transcript: recorder?.transcript,
      ),
    );
  }

  Future<void> _exportCompletedMatchReport(
    ClassicHareegRoundResultPresentation presentation,
  ) {
    final controller = _controller;
    final recorder = _recorder;
    return _exportMatchReport(
      (app, generatedAt) => ClassicHareegMatchReport.completed(
        app: app,
        platform: currentMatchReportPlatform(),
        generatedAt: generatedAt,
        snapshot: controller.toSnapshot(savedAt: generatedAt),
        roundResult: presentation.result,
        matchProgress: presentation.progress,
        diagnostics: recorder?.diagnostics,
        transcript: recorder?.transcript,
      ),
    );
  }

  /// Confirms the export, builds the report via [buildReport] and hands it to
  /// the share sheet or the clipboard, as the player chose.
  Future<void> _exportMatchReport(
    ClassicHareegMatchReport Function(
      MatchReportAppMetadata app,
      DateTime generatedAt,
    )
    buildReport,
  ) async {
    final choice = await showMatchReportConfirmation(
      context,
      highContrast: widget.preferences.highContrastCards,
    );
    if (!mounted || choice == null) {
      return;
    }
    final app = await HareegAppMetadata.reportMetadata();
    if (!mounted) {
      return;
    }
    final ClassicHareegMatchReport report;
    try {
      report = buildReport(app, DateTime.now().toUtc());
    } on Object catch (error, stackTrace) {
      debugPrint('[hareeg:reports] Failed to generate match report: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        showLoungeToast(
          context,
          message: context.strings.matchReportGenerationFailed,
          icon: Icons.error_outline,
          isError: true,
        );
      }
      return;
    }
    switch (choice) {
      case MatchReportExportChoice.share:
        await _shareOrOfferCopy(report);
      case MatchReportExportChoice.copy:
        await _copyMatchReport(report);
    }
  }

  Future<void> _shareOrOfferCopy(ClassicHareegMatchReport report) async {
    final strings = context.strings;
    final attempt = await _exporter.share(report);
    if (!mounted) {
      return;
    }
    if (attempt.shared) {
      showLoungeToast(
        context,
        message: strings.matchReportShareReady,
        actionLabel: strings.copyReport,
        onActionPressed: () {
          unawaited(_copyMatchReport(report));
        },
      );
      return;
    }
    showLoungeToast(
      context,
      message: strings.matchReportCopyFallback,
      icon: Icons.error_outline,
      isError: true,
      actionLabel: strings.copyReport,
      onActionPressed: () {
        unawaited(_copyMatchReport(report));
      },
    );
  }

  Future<void> _copyMatchReport(ClassicHareegMatchReport report) async {
    final strings = context.strings;
    try {
      await _exporter.copy(report);
      if (!mounted) {
        return;
      }
      showLoungeToast(context, message: strings.matchReportCopied);
    } on Object {
      if (!mounted) {
        return;
      }
      showLoungeToast(
        context,
        message: strings.matchReportCopyFailed,
        icon: Icons.error_outline,
        isError: true,
      );
    }
  }
}
