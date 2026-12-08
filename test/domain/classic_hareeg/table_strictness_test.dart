import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/table_strictness.dart';

void main() {
  group('TableStrictness', () {
    group('fromName', () {
      test('parses known enum names', () {
        expect(TableStrictness.fromName('coaching'), TableStrictness.coaching);
        expect(TableStrictness.fromName('standard'), TableStrictness.standard);
        expect(TableStrictness.fromName('strict'), TableStrictness.strict);
        expect(TableStrictness.fromName('table'), TableStrictness.table);
      });

      test('falls back to standard for null input', () {
        expect(TableStrictness.fromName(null), TableStrictness.standard);
      });

      test('falls back to standard for unknown names', () {
        expect(TableStrictness.fromName(''), TableStrictness.standard);
        expect(
          TableStrictness.fromName('hardTable17'),
          TableStrictness.standard,
        );
        expect(TableStrictness.fromName('???'), TableStrictness.standard);
      });

      test('round-trips through enum name serialization', () {
        for (final tier in TableStrictness.values) {
          expect(TableStrictness.fromName(tier.name), tier);
        }
      });
    });
  });
}
