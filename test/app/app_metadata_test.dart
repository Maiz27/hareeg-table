import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/app/app_metadata.dart';
import 'package:hareeg_table/data/updates/installed_version_source.dart';

import '../data/updates/update_test_doubles.dart';

void main() {
  test('report metadata carries the installed version and build', () async {
    final app = await HareegAppMetadata.reportMetadata(
      const FakeInstalledVersionSource('1.0.0-alpha.14', buildNumber: '518400'),
    );

    expect(app.version, '1.0.0-alpha.14');
    expect(app.buildNumber, '518400');
  });

  test('a failed or empty lookup is reported as unknown', () async {
    for (final source in <InstalledVersionSource>[
      const _ThrowingVersionSource(),
      const FakeInstalledVersionSource('', buildNumber: ''),
    ]) {
      final app = await HareegAppMetadata.reportMetadata(source);

      expect(app.version, HareegAppMetadata.unknown);
      expect(app.buildNumber, HareegAppMetadata.unknown);
      expect(app.appId, HareegAppMetadata.appId);
    }
  });
}

class _ThrowingVersionSource implements InstalledVersionSource {
  const _ThrowingVersionSource();

  @override
  Future<String> installedVersion() => throw Exception('no platform');

  @override
  Future<String> installedBuildNumber() => throw Exception('no platform');
}
