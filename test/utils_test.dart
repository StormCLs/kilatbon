import 'package:flutter_test/flutter_test.dart';
import 'package:kilatbon/utils/date_formatter.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';

void main() {
  group('RupiahFormatter', () {
    test('format tanpa simbol', () {
      expect(RupiahFormatter.format(10000, withSymbol: false), '10.000');
      expect(RupiahFormatter.format(123456789, withSymbol: false), '123.456.789');
    });

    test('format dengan simbol', () {
      expect(RupiahFormatter.format(10000), 'Rp 10.000');
      expect(RupiahFormatter.format(123456789), 'Rp 123.456.789');
    });
  });

  group('DateTimeFormatter', () {
    test('formatReceipt menghasilkan format yang benar', () {
      final dateTime = DateTime(2024, 6, 15, 14, 30);
      final formatted = DateTimeFormatter.formatReceipt(dateTime);
      expect(formatted, '15/06/2024 14:30');
    });
  });
}