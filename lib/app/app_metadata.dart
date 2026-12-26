import 'package:flutter/foundation.dart';

import '../data/updates/installed_version_source.dart';
import '../domain/classic_hareeg/reporting/classic_hareeg_match_report.dart';

/// App metadata used by diagnostic exports.
abstract final class HareegAppMetadata {
  /// App/package identifier used by release builds.
  static const appId = 'com.maiz27.hareegtable';

  /// Human-readable app name.
  static const appName = 'Hareeg Table';

  /// Reported in place of a version or build number that cannot be read.
  static const unknown = 'unknown';

  /// App metadata for match reports, read from the running build.
  ///
  /// Never throws: a failed lookup must not cost the player the report.
  static Future<MatchReportAppMetadata> reportMetadata([
    InstalledVersionSource source = const PackageInfoInstalledVersionSource(),
  ]) async {
    var version = '';
    var buildNumber = '';
    try {
      version = await source.installedVersion();
      buildNumber = await source.installedBuildNumber();
    } on Object catch (error) {
      debugPrint('[hareeg:reports] Installed version lookup failed: $error');
    }
    return MatchReportAppMetadata(
      appId: appId,
      appName: appName,
      version: version.isEmpty ? unknown : version,
      buildNumber: buildNumber.isEmpty ? unknown : buildNumber,
    );
  }
}
