import 'package:package_info_plus/package_info_plus.dart';

/// Reads the version of the build that is running.
abstract interface class InstalledVersionSource {
  /// The installed version name, e.g. `1.0.0-alpha.12`.
  Future<String> installedVersion();

  /// The installed build number; empty when the platform reports none.
  Future<String> installedBuildNumber();
}

/// Reads the native version through `package_info_plus`.
///
/// Release builds set it from `version.txt`; debug builds report pubspec's
/// `1.0.0-alpha.1`.
class PackageInfoInstalledVersionSource implements InstalledVersionSource {
  /// Creates the package-info reader.
  const PackageInfoInstalledVersionSource();

  @override
  Future<String> installedVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  @override
  Future<String> installedBuildNumber() async {
    final info = await PackageInfo.fromPlatform();
    return info.buildNumber;
  }
}
