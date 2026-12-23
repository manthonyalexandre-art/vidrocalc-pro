import 'dart:math' as math;

import '../theme/calc_theme.dart';

class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.expression,
    required this.result,
    required this.rawResult,
    required this.timestampMs,
    this.favorite = false,
  });

  final String id;
  final String expression;
  final String result;
  final String rawResult;
  final int timestampMs;
  final bool favorite;

  HistoryEntry copyWith({bool? favorite}) => HistoryEntry(
        id: id,
        expression: expression,
        result: result,
        rawResult: rawResult,
        timestampMs: timestampMs,
        favorite: favorite ?? this.favorite,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'expression': expression,
        'result': result,
        'rawResult': rawResult,
        'timestampMs': timestampMs,
        'favorite': favorite,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        id: json['id'] as String? ?? '${DateTime.now().microsecondsSinceEpoch}',
        expression: json['expression'] as String? ?? '',
        result: json['result'] as String? ?? '0',
        rawResult: json['rawResult'] as String? ?? '0',
        timestampMs: (json['timestampMs'] as num?)?.toInt() ??
            DateTime.now().millisecondsSinceEpoch,
        favorite: json['favorite'] as bool? ?? false,
      );
}

class CalcEngine {
  static final math.Random _random = math.Random();

  String _expression = '';
  String _lastExpression = '';
  String _displayValue = '0';
  String _errorMessage = '';
  bool _justEvaluated = false;
  double _memory = 0.0;
  bool _hasMemory = false;

  String get expression => _expression;
  String get lastExpression => _lastExpression;
  String get rawDisplay => _displayValue;
  String get errorMessage => _errorMessage;
  bool get hasError => _errorMessage.isNotEmpty;
  bool get justEvaluated => _justEvaluated;
  bool get hasMemory => _hasMemory;
  double get memoryValue => _memory;

  bool get canClearSingle => _expression.isNotEmpty && !_justEvaluated;

  void resetAll() {
    _expression = '';
    _lastExpression = '';
    _displayValue = '0';
    _errorMessage = '';
    _justEvaluated = false;
  }

  void backspace() {
    if (_errorMessage.isNotEmpty || _justEvaluated) {
      resetAll();
      return;
    }
    if (_expression.isEmpty) return;

    // Remove multi-char function tokens cleanly
    const tokens = [
      'asinh(',
      'acosh(',
      'atanh(',
      'asin(',
      'acos(',
      'atan(',
      'sinh(',
      'cosh(',
      'tanh(',
      'sin(',
      'cos(',
      'tan(',
      'log(',
      'ln(',
      '√(',
      '∛(',
    ];
    for (final t in tokens) {
      if (_expression.endsWith(t)) {
        _expression = _expression.substring(0, _expression.length - t.length);
        return;
      }
    }
    _expression = _expression.substring(0, _expression.length - 1);
  }

  void loadRawValue(String raw) {
    _errorMessage = '';
    _justEvaluated = false;
    _lastExpression = '';
    final sanitized = raw.replaceAll('−', '-').trim();
    _expression = sanitized == '0' ? '' : sanitized;
    _displayValue = sanitized.isEmpty ? '0' : sanitized;
  }

  void loadExpression(String expr) {
    _errorMessage = '';
    _justEvaluated = false;
    _lastExpression = '';
    _expression = expr;
  }

  void inputDigit(String d) {
    if (_errorMessage.isNotEmpty || _justEvaluated) {
      _expression = '';
      _lastExpression = '';
      _errorMessage = '';
      _justEvaluated = false;
    }
    if (_expression == '0') {
      _expression = d;
      return;
    }
    // Avoid leading zero like "5+00"
    if (RegExp(r'[+\-×÷^(]0$').hasMatch(_expression)) {
      _expression = _expression.substring(0, _expression.length - 1) + d;
      return;
    }
    // Implicit multiply after closing paren, constant, or factorial
    if (_expression.isNotEmpty) {
      final last = _expression[_expression.length - 1];
      if (last == ')' || last == 'π' || last == 'e' || last == '!' || last == '%') {
        _expression += '×';
      }
    }
    _expression += d;
  }

  void inputDecimal() {
    if (_errorMessage.isNotEmpty || _justEvaluated) {
      _expression = '0.';
      _lastExpression = '';
      _errorMessage = '';
      _justEvaluated = false;
      return;
    }
    if (_expression.isEmpty) {
      _expression = '0.';
      return;
    }
    // Find current number segment
    final match = RegExp(r'[0-9.]+$').firstMatch(_expression);
    if (match != null) {
      if (match.group(0)!.contains('.')) return;
      _expression += '.';
    } else {
      final last = _expression[_expression.length - 1];
      if (last == ')' || last == 'π' || last == 'e' || last == '!' || last == '%') {
        _expression += '×0.';
      } else {
        _expression += '0.';
      }
    }
  }

  void inputOperator(String op) {
    if (_errorMessage.isNotEmpty) {
      _errorMessage = '';
      _expression = '';
      return;
    }
    if (_justEvaluated) {
      _justEvaluated = false;
      _expression = _displayValue;
    }
    if (_expression.isEmpty) {
      if (op == '-') {
        _expression = '-';
      } else {
        _expression = '0$op';
      }
      return;
    }
    final last = _expression[_expression.length - 1];
    if ('+−-×÷^'.contains(last)) {
      _expression = _expression.substring(0, _expression.length - 1) + op;
    } else if (last == '(') {
      if (op == '-') _expression += '-';
    } else {
      _expression += op;
    }
  }

  void inputPercent() {
    if (_errorMessage.isNotEmpty) return;
    if (_justEvaluated) {
      _expression = _displayValue;
      _justEvaluated = false;
    }
    if (_expression.isEmpty) return;
    final last = _expression[_expression.length - 1];
    if (RegExp(r'[0-9πe)!]$').hasMatch(last)) {
      _expression += '%';
    }
  }

  void toggleSign() {
    if (_errorMessage.isNotEmpty) return;
    if (_justEvaluated) {
      if (_displayValue.startsWith('-')) {
        _displayValue = _displayValue.substring(1);
      } else if (_displayValue != '0') {
        _displayValue = '-$_displayValue';
      }
      _expression = _displayValue;
      _justEvaluated = false;
      return;
    }
    if (_expression.isEmpty) {
      _expression = '-';
      return;
    }
    if (_expression == '-') {
      _expression = '';
      return;
    }
    // Toggle sign on trailing number
    final match = RegExp(r'(\(-)?([0-9.]+)\)?$').firstMatch(_expression);
    if (match != null) {
      final start = match.start;
      final prefix = _expression.substring(0, start);
      final whole = match.group(0)!;
      if (whole.startsWith('(-') && whole.endsWith(')')) {
        _expression = prefix + whole.substring(2, whole.length - 1);
      } else if (prefix.isEmpty && whole.startsWith('-')) {
        _expression = whole.substring(1);
      } else if (prefix == '-') {
        _expression = whole;
      } else if (prefix.isEmpty) {
        _expression = '-$whole';
      } else {
        _expression = '$prefix(-$whole)';
      }
    } else {
      _expression += '(-';
    }
  }

  void inputConstant(String symbol) {
    if (_errorMessage.isNotEmpty || _justEvaluated) {
      _expression = '';
      _lastExpression = '';
      _errorMessage = '';
      _justEvaluated = false;
    }
    if (_expression.isNotEmpty) {
      final last = _expression[_expression.length - 1];
      if (RegExp(r'[0-9.)πe!%]$').hasMatch(last)) {
        _expression += '×';
      }
    }
    _expression += symbol;
  }

  void inputRandom() {
    final val = _random.nextDouble();
    final formatted = val.toStringAsFixed(6);
    if (_errorMessage.isNotEmpty || _justEvaluated) {
      _expression = formatted;
      _errorMessage = '';
      _justEvaluated = false;
      return;
    }
    if (_expression.isNotEmpty &&
        RegExp(r'[0-9.)πe!%]$').hasMatch(_expression[_expression.length - 1])) {
      _expression += '×';
    }
    _expression += formatted;
  }

  void inputParen(String p) {
    if (_errorMessage.isNotEmpty) {
      _errorMessage = '';
      _expression = '';
    }
    if (_justEvaluated) {
      if (p == '(') {
        _expression = '';
      } else {
        _expression = _displayValue;
      }
      _justEvaluated = false;
    }
    if (p == '(') {
      if (_expression.isNotEmpty &&
          RegExp(r'[0-9.)πe!%]$').hasMatch(_expression[_expression.length - 1])) {
        _expression += '×';
      }
      _expression += '(';
    } else {
      final open = '('.allMatches(_expression).length;
      final close = ')'.allMatches(_expression).length;
      if (open > close &&
          _expression.isNotEmpty &&
          !'(+-−×÷^'.contains(_expression[_expression.length - 1])) {
        _expression += ')';
      }
    }
  }

  void inputFunction(String fnToken) {
    if (_errorMessage.isNotEmpty) {
      _errorMessage = '';
      _expression = '';
    }
    if (_justEvaluated) {
      _justEvaluated = false;
      _expression = '$fnToken$_displayValue)';
      return;
    }
    if (_expression.isNotEmpty &&
        RegExp(r'[0-9.)πe!%]$').hasMatch(_expression[_expression.length - 1])) {
      _expression += '×';
    }
    _expression += fnToken;
  }

  void inputSuffix(String suffix) {
    if (_errorMessage.isNotEmpty) return;
    if (_justEvaluated) {
      _justEvaluated = false;
      _expression = _displayValue;
    }
    if (_expression.isEmpty) {
      if (suffix == '^2' || suffix == '^3' || suffix == '!') {
        _expression = '0$suffix';
      }
      return;
    }
    final last = _expression[_expression.length - 1];
    if (RegExp(r'[0-9.)πe!%]$').hasMatch(last)) {
      _expression += suffix;
    }
  }

  void inputReciprocal() {
    if (_errorMessage.isNotEmpty) return;
    if (_justEvaluated) {
      _justEvaluated = false;
      _expression = '1÷($_displayValue)';
      return;
    }
    if (_expression.isEmpty) {
      _expression = '1÷(';
    } else {
      _expression = '1÷($_expression)';
    }
  }

  void inputEE() {
    if (_errorMessage.isNotEmpty) return;
    if (_justEvaluated) {
      _expression = _displayValue;
      _justEvaluated = false;
    }
    if (_expression.isEmpty) {
      _expression = '1×10^(';
      return;
    }
    final last = _expression[_expression.length - 1];
    if (RegExp(r'[0-9.)πe]$').hasMatch(last)) {
      _expression += '×10^(';
    }
  }

  void memoryClear() {
    _memory = 0;
    _hasMemory = false;
  }

  void memoryAdd(bool useRadians) {
    final val = _currentNumericValue(useRadians);
    if (val != null && val.isFinite) {
      _memory += val;
      _hasMemory = true;
    }
  }

  void memorySub(bool useRadians) {
    final val = _currentNumericValue(useRadians);
    if (val != null && val.isFinite) {
      _memory -= val;
      _hasMemory = true;
    }
  }

  void memoryRecall() {
    if (!_hasMemory) return;
    final raw = _doubleToRaw(_memory);
    if (_errorMessage.isNotEmpty || _justEvaluated) {
      _expression = raw;
      _errorMessage = '';
      _justEvaluated = false;
    } else if (_expression.isNotEmpty &&
        RegExp(r'[0-9.)πe!%]$').hasMatch(_expression[_expression.length - 1])) {
      _expression += '×$raw';
    } else {
      _expression += raw;
    }
  }

  double? _currentNumericValue(bool useRadians) {
    if (_justEvaluated) {
      return double.tryParse(_displayValue);
    }
    if (_expression.isEmpty) return 0;
    return tryEvaluate(_expression, useRadians: useRadians);
  }

  String previewExpression(CalcSettings settings) {
    if (_errorMessage.isNotEmpty || _justEvaluated || _expression.isEmpty) {
      return '';
    }
    final val = tryEvaluate(_expression, useRadians: settings.useRadians);
    if (val == null || !val.isFinite) return '';
    return formatNumber(_doubleToRaw(val), settings);
  }

  HistoryEntry? evaluate(CalcSettings settings) {
    if (_expression.isEmpty) return null;
    final balanced = _autoBalanceParens(_expression);
    try {
      final result = _Parser(balanced, useRadians: settings.useRadians).parse();
      if (result.isNaN || result.isInfinite) {
        _errorMessage = 'Erro matemático';
        _lastExpression = balanced;
        _justEvaluated = true;
        return null;
      }
      final raw = _doubleToRaw(result);
      final formatted = formatNumber(raw, settings);
      final entry = HistoryEntry(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        expression: formatExpressionDisplay(balanced, settings),
        result: formatted,
        rawResult: raw,
        timestampMs: DateTime.now().millisecondsSinceEpoch,
      );
      _lastExpression = balanced;
      _displayValue = raw;
      _expression = raw;
      _errorMessage = '';
      _justEvaluated = true;
      return entry;
    } on _CalcException catch (e) {
      _errorMessage = e.message;
      _lastExpression = balanced;
      _justEvaluated = true;
      return null;
    } catch (_) {
      _errorMessage = 'Expressão inválida';
      _lastExpression = balanced;
      _justEvaluated = true;
      return null;
    }
  }

  double? tryEvaluate(String expr, {required bool useRadians}) {
    if (expr.isEmpty) return null;
    // Strip trailing operator for smoother live preview
    var candidate = expr;
    while (candidate.isNotEmpty &&
        '+−-×÷^('.contains(candidate[candidate.length - 1])) {
      candidate = candidate.substring(0, candidate.length - 1);
    }
    if (candidate.isEmpty) return null;
    final balanced = _autoBalanceParens(candidate);
    try {
      final result = _Parser(balanced, useRadians: useRadians).parse();
      if (result.isNaN || result.isInfinite) return null;
      return result;
    } catch (_) {
      return null;
    }
  }

  String _autoBalanceParens(String expr) {
    final open = '('.allMatches(expr).length;
    final close = ')'.allMatches(expr).length;
    if (open > close) {
      return expr + (')' * (open - close));
    }
    return expr;
  }

  static String _doubleToRaw(double val) {
    if (val == 0 || (val.abs() < 1e-14 && val != 0)) return '0';
    if (val.abs() >= 1e13 || (val.abs() > 0 && val.abs() < 1e-9)) {
      return val.toStringAsExponential(8).replaceAll(RegExp(r'\.?0+e'), 'e');
    }
    var s = val.toStringAsPrecision(12);
    if (s.contains('e') || s.contains('E')) {
      return s.replaceAll(RegExp(r'\.?0+e'), 'e');
    }
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '');
      s = s.replaceAll(RegExp(r'\.$'), '');
    }
    return s == '-0' ? '0' : s;
  }

  static String formatNumber(String raw, CalcSettings settings) {
    if (raw.isEmpty) return '0';
    final thousandsSep = settings.numberFormat == NumberFormatStyle.br ? '.' : ',';
    final decimalSep = settings.numberFormat == NumberFormatStyle.br ? ',' : '.';

    if (raw.contains('e') || raw.contains('E')) {
      final parts = raw.toLowerCase().split('e');
      final mantissa = parts[0].replaceAll('.', decimalSep);
      return '${mantissa}e${parts[1]}';
    }

    final parsed = double.tryParse(raw);
    if (parsed == null) return raw.replaceAll('.', decimalSep);

    if (settings.decimalPlaces >= 0 && parsed.isFinite) {
      final fixed = parsed.toStringAsFixed(settings.decimalPlaces);
      final fixedParts = fixed.split('.');
      final intPart = _addThousands(fixedParts[0], thousandsSep);
      if (fixedParts.length == 2) {
        return '$intPart$decimalSep${fixedParts[1]}';
      }
      return intPart;
    }

    final isNeg = raw.startsWith('-');
    final unsigned = isNeg ? raw.substring(1) : raw;
    final parts = unsigned.split('.');
    final intPart = _addThousands(parts[0], thousandsSep);
    final sign = isNeg ? '−' : '';
    if (parts.length == 2) {
      return '$sign$intPart$decimalSep${parts[1]}';
    }
    return '$sign$intPart';
  }

  static String _addThousands(String digits, String sep) {
    final isNeg = digits.startsWith('-');
    final clean = isNeg ? digits.substring(1) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < clean.length; i++) {
      final remaining = clean.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(sep);
      }
      buffer.write(clean[i]);
    }
    return isNeg ? '−$buffer' : buffer.toString();
  }

  static String formatExpressionDisplay(String expr, CalcSettings settings) {
    if (expr.isEmpty) return '0';
    final decSep = settings.numberFormat == NumberFormatStyle.br ? ',' : '.';
    final thouSep = settings.numberFormat == NumberFormatStyle.br ? '.' : ',';

    // Format standalone numbers inside expression cleanly while typing
    final buffer = StringBuffer();
    final regex = RegExp(r'[0-9]+\.?[0-9]*|\.[0-9]+');
    var lastEnd = 0;
    for (final m in regex.allMatches(expr)) {
      buffer.write(expr.substring(lastEnd, m.start).replaceAll('-', '−'));
      final token = m.group(0)!;
      if (token.contains('.')) {
        final parts = token.split('.');
        final intPart = parts[0].isEmpty ? '0' : _addThousands(parts[0], thouSep);
        buffer.write('$intPart$decSep${parts[1]}');
      } else {
        buffer.write(_addThousands(token, thouSep));
      }
      lastEnd = m.end;
    }
    buffer.write(expr.substring(lastEnd).replaceAll('-', '−'));
    return buffer
        .toString()
        .replaceAll('+', ' + ')
        .replaceAll('×', ' × ')
        .replaceAll('÷', ' ÷ ')
        .replaceAll('  ', ' ')
        .trim();
  }

  String activeDisplayText(CalcSettings settings) {
    if (_errorMessage.isNotEmpty) return _errorMessage;
    if (_justEvaluated) {
      return formatNumber(_displayValue, settings);
    }
    if (_expression.isEmpty) return '0';
    return formatExpressionDisplay(_expression, settings);
  }
}

class _CalcException implements Exception {
  _CalcException(this.message);
  final String message;
}

class _Parser {
  _Parser(this.input, {required this.useRadians});

  final String input;
  final bool useRadians;
  int _pos = 0;

  double parse() {
    final result = _parseAddSub();
    if (_pos < input.length) {
      throw _CalcException('Sintaxe inválida');
    }
    return result;
  }

  String? get _peek => _pos < input.length ? input[_pos] : null;

  bool _match(String expected) {
    if (input.startsWith(expected, _pos)) {
      _pos += expected.length;
      return true;
    }
    return false;
  }

  double _parseAddSub() {
    var left = _parseMulDiv();
    while (_pos < input.length) {
      final ch = input[_pos];
      if (ch == '+') {
        _pos++;
        // iPhone-style percent addition: A + B% = A + (A * B / 100)
        final pctCheck = _tryParseTrailingPercent();
        if (pctCheck != null) {
          left = left + (left * pctCheck / 100.0);
        } else {
          left += _parseMulDiv();
        }
      } else if (ch == '-' || ch == '−') {
        _pos++;
        final pctCheck = _tryParseTrailingPercent();
        if (pctCheck != null) {
          left = left - (left * pctCheck / 100.0);
        } else {
          left -= _parseMulDiv();
        }
      } else {
        break;
      }
    }
    return left;
  }

  double? _tryParseTrailingPercent() {
    final saved = _pos;
    final match = RegExp(r'^([0-9]+\.?[0-9]*|\.[0-9]+)%').firstMatch(input.substring(_pos));
    if (match != null) {
      final nextIdx = _pos + match.group(0)!.length;
      if (nextIdx >= input.length || '+-−)'.contains(input[nextIdx])) {
        _pos = nextIdx;
        return double.tryParse(match.group(1)!);
      }
    }
    _pos = saved;
    return null;
  }

  double _parseMulDiv() {
    var left = _parseUnary();
    while (_pos < input.length) {
      final ch = input[_pos];
      if (ch == '×' || ch == '*') {
        _pos++;
        left *= _parseUnary();
      } else if (ch == '÷' || ch == '/') {
        _pos++;
        final right = _parseUnary();
        if (right == 0) throw _CalcException('Divisão por zero');
        left /= right;
      } else {
        break;
      }
    }
    return left;
  }

  double _parseUnary() {
    if (_match('+') ) return _parseUnary();
    if (_match('-') || _match('−')) return -_parseUnary();
    return _parsePower();
  }

  double _parsePower() {
    var base = _parsePostfix();
    if (_match('^')) {
      final exp = _parseUnary();
      final res = math.pow(base, exp).toDouble();
      if (res.isNaN) throw _CalcException('Erro matemático');
      return res;
    }
    return base;
  }

  double _parsePostfix() {
    var val = _parsePrimary();
    while (_pos < input.length) {
      if (_match('%')) {
        val /= 100.0;
      } else if (_match('!')) {
        if (val < 0 || val > 170 || (val - val.round()).abs() > 1e-12) {
          throw _CalcException('Fatorial inválido');
        }
        val = _factorial(val.round());
      } else {
        break;
      }
    }
    return val;
  }

  double _factorial(int n) {
    var acc = 1.0;
    for (var i = 2; i <= n; i++) {
      acc *= i;
    }
    return acc;
  }

  double _parsePrimary() {
    if (_match('(')) {
      final val = _parseAddSub();
      if (!_match(')')) {
        throw _CalcException('Parêntese aberto');
      }
      return val;
    }
    if (_match('π')) return math.pi;
    if (_match('e')) {
      // Avoid matching scientific notation 'e' if part of number handled below
      return math.e;
    }

    // Named functions
    final funcs = <String, double Function(double)>{
      'asinh(': (x) => math.log(x + math.sqrt(x * x + 1)),
      'acosh(': (x) {
        if (x < 1) throw _CalcException('Domínio inválido');
        return math.log(x + math.sqrt(x * x - 1));
      },
      'atanh(': (x) {
        if (x.abs() >= 1) throw _CalcException('Domínio inválido');
        return 0.5 * math.log((1 + x) / (1 - x));
      },
      'asin(': (x) {
        if (x < -1 || x > 1) throw _CalcException('Domínio inválido');
        final r = math.asin(x);
        return useRadians ? r : r * 180.0 / math.pi;
      },
      'acos(': (x) {
        if (x < -1 || x > 1) throw _CalcException('Domínio inválido');
        final r = math.acos(x);
        return useRadians ? r : r * 180.0 / math.pi;
      },
      'atan(': (x) {
        final r = math.atan(x);
        return useRadians ? r : r * 180.0 / math.pi;
      },
      'sinh(': (x) => (math.exp(x) - math.exp(-x)) / 2,
      'cosh(': (x) => (math.exp(x) + math.exp(-x)) / 2,
      'tanh(': (x) {
        final ex = math.exp(x);
        final emx = math.exp(-x);
        return (ex - emx) / (ex + emx);
      },
      'sin(': (x) => _cleanTrig(math.sin(_toRad(x))),
      'cos(': (x) => _cleanTrig(math.cos(_toRad(x))),
      'tan(': (x) {
        final c = math.cos(_toRad(x));
        if (c.abs() < 1e-12) throw _CalcException('Indefinido');
        return _cleanTrig(math.sin(_toRad(x)) / c);
      },
      'log(': (x) {
        if (x <= 0) throw _CalcException('Log inválido');
        return math.log(x) / math.ln10;
      },
      'ln(': (x) {
        if (x <= 0) throw _CalcException('Ln inválido');
        return math.log(x);
      },
      '√(': (x) {
        if (x < 0) throw _CalcException('Raiz inválida');
        return math.sqrt(x);
      },
      '∛(': (x) => x < 0
          ? -math.pow(-x, 1 / 3).toDouble()
          : math.pow(x, 1 / 3).toDouble(),
    };

    for (final entry in funcs.entries) {
      if (_match(entry.key)) {
        final arg = _parseAddSub();
        if (!_match(')')) {
          throw _CalcException('Parêntese aberto');
        }
        return entry.value(arg);
      }
    }

    // Number literal (with optional scientific notation)
    final start = _pos;
    while (_pos < input.length &&
        (RegExp(r'[0-9.]').hasMatch(input[_pos]))) {
      _pos++;
    }
    if (_pos > start) {
      // Optional exponent part like 1.5e+10
      if (_pos < input.length && (input[_pos] == 'e' || input[_pos] == 'E')) {
        final expStart = _pos;
        final next = _pos + 1;
        if (next < input.length &&
            (input[next] == '+' ||
                input[next] == '-' ||
                RegExp(r'[0-9]').hasMatch(input[next]))) {
          _pos = next;
          if (_peek == '+' || _peek == '-') _pos++;
          final digitStart = _pos;
          while (_pos < input.length && RegExp(r'[0-9]').hasMatch(input[_pos])) {
            _pos++;
          }
          if (_pos == digitStart) {
            _pos = expStart;
          }
        }
      }
      final numStr = input.substring(start, _pos);
      final parsed = double.tryParse(numStr);
      if (parsed == null) throw _CalcException('Número inválido');
      return parsed;
    }

    throw _CalcException('Expressão inválida');
  }

  double _toRad(double x) => useRadians ? x : x * math.pi / 180.0;
  double _cleanTrig(double v) => v.abs() < 1e-12 ? 0.0 : v;
}
