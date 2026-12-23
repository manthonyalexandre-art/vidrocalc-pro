import 'package:flutter_test/flutter_test.dart';
import 'package:vidro_calc/engine/calc_engine.dart';
import 'package:vidro_calc/engine/unit_converter.dart';
import 'package:vidro_calc/theme/calc_theme.dart';

void main() {
  group('CalcEngine', () {
    const br = CalcSettings(numberFormat: NumberFormatStyle.br);

    test('basic arithmetic and precedence', () {
      final e = CalcEngine();
      e.loadExpression('2+3×4');
      final entry = e.evaluate(br);
      expect(entry, isNotNull);
      expect(entry!.rawResult, '14');
      expect(entry.result, '14');
    });

    test('iPhone-style percent addition', () {
      final e = CalcEngine();
      e.loadExpression('200+10%');
      final entry = e.evaluate(br);
      expect(entry!.rawResult, '220');
    });

    test('scientific trig in degrees', () {
      final e = CalcEngine();
      e.loadExpression('sin(30)+cos(60)');
      final entry = e.evaluate(br);
      expect(double.parse(entry!.rawResult), closeTo(1.0, 1e-9));
    });

    test('factorial and square root', () {
      final e = CalcEngine();
      e.loadExpression('5!+√(144)');
      final entry = e.evaluate(br);
      expect(entry!.rawResult, '132');
    });

    test('BR number formatting', () {
      expect(CalcEngine.formatNumber('1234567.89', br), '1.234.567,89');
      const us = CalcSettings(numberFormat: NumberFormatStyle.us);
      expect(CalcEngine.formatNumber('1234567.89', us), '1,234,567.89');
    });

    test('division by zero produces error', () {
      final e = CalcEngine();
      e.loadExpression('10÷0');
      final entry = e.evaluate(br);
      expect(entry, isNull);
      expect(e.hasError, isTrue);
    });
  });

  group('UnitConverter', () {
    test('celsius to fahrenheit', () {
      final temp = kUnitCategories.firstWhere((c) => c.id == 'temp');
      final c = temp.units.firstWhere((u) => u.id == 'C');
      final f = temp.units.firstWhere((u) => u.id == 'F');
      expect(convertUnitValue(category: temp, from: c, to: f, value: 100), closeTo(212, 1e-9));
    });

    test('km to m', () {
      final len = kUnitCategories.firstWhere((c) => c.id == 'length');
      final km = len.units.firstWhere((u) => u.id == 'km');
      final m = len.units.firstWhere((u) => u.id == 'm');
      expect(convertUnitValue(category: len, from: km, to: m, value: 2.5), closeTo(2500, 1e-9));
    });
  });
}
