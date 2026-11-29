import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/core/utils/initials_helper.dart';

void main() {
  group('getInitialsFromName', () {
    test('mengembalikan fallback saat nama null atau kosong', () {
      expect(getInitialsFromName(null), 'A');
      expect(getInitialsFromName(''), 'A');
      expect(getInitialsFromName('   ', fallback: 'U'), 'U');
    });

    test('mengambil 1 huruf kapital untuk nama satu kata', () {
      expect(getInitialsFromName('revalino'), 'R');
      expect(getInitialsFromName('  Siti  '), 'S');
    });

    test('mengambil 2 huruf kapital dari dua kata pertama', () {
      expect(getInitialsFromName('David Beckham'), 'DB');
      expect(getInitialsFromName('Muhammad   Rizky   Pratama'), 'MR');
    });
  });
}
