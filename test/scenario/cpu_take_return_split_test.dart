import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/classic_hareeg_setup.dart';

/// The take-return sweep runs one file per difficulty so the files run in
/// parallel. A new difficulty must get its own file, or it would silently skip
/// the sweep the old `CpuDifficulty.values` loop gave it for free.
void main() {
  test('every CPU difficulty has a take-return sweep file', () {
    final pattern = RegExp(r'^cpu_take_return_(\w+)_scenario_test\.dart$');
    final covered = Directory('test/scenario')
        .listSync()
        .map((entity) => entity.uri.pathSegments.last)
        .map(pattern.firstMatch)
        .whereType<RegExpMatch>()
        .map((match) => match.group(1)!)
        .toSet();

    expect(covered, {for (final d in CpuDifficulty.values) d.name});
  });
}
