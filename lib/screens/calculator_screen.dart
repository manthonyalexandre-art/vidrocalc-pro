import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/calc_engine.dart';
import '../services/storage_service.dart';
import '../theme/calc_theme.dart';
import '../widgets/ambient_background.dart';
import '../widgets/calc_button.dart';
import '../widgets/converter_sheet.dart';
import '../widgets/glass_surface.dart';
import '../widgets/history_sheet.dart';
import '../widgets/theme_studio_sheet.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    required this.settings,
    required this.history,
    required this.storage,
    required this.onSettingsChanged,
    required this.onHistoryChanged,
  });

  final CalcSettings settings;
  final List<HistoryEntry> history;
  final StorageService storage;
  final ValueChanged<CalcSettings> onSettingsChanged;
  final ValueChanged<List<HistoryEntry>> onHistoryChanged;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalcEngine _engine = CalcEngine();
  bool _secondMode = false;
  String? _toastText;
  int _toastToken = 0;

  String? get _activeTrailingOp {
    if (_engine.justEvaluated || _engine.expression.isEmpty) return null;
    final last = _engine.expression[_engine.expression.length - 1];
    if ('+−-×÷'.contains(last)) return last;
    return null;
  }

  void _feedback({bool heavy = false}) {
    widget.storage.playTapFeedback(
      haptics: widget.settings.hapticsEnabled,
      sound: widget.settings.soundEnabled,
      heavy: heavy,
    );
  }

  void _showToast(String message) {
    final token = ++_toastToken;
    setState(() => _toastText = message);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted && token == _toastToken) {
        setState(() => _toastText = null);
      }
    });
  }

  Future<void> _copyText(String text, {String label = 'Copiado'}) async {
    await Clipboard.setData(ClipboardData(text: text));
    _feedback();
    _showToast('$label: $text');
  }

  Future<void> _pasteNumber() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text?.trim();
    if (raw == null || raw.isEmpty) return;
    final cleaned = raw
        .replaceAll('R\$', '')
        .replaceAll(' ', '')
        .replaceAll(RegExp(r'\.(?=\d{3}(?:[,.]|$))'), '')
        .replaceAll(',', '.');
    if (double.tryParse(cleaned) != null) {
      setState(() => _engine.loadRawValue(cleaned));
      _feedback();
      _showToast('Valor colado');
    } else {
      _showToast('Nenhum número válido na área');
    }
  }

  void _handleEquals() {
    _feedback(heavy: true);
    setState(() {
      final entry = _engine.evaluate(widget.settings);
      if (entry != null) {
        final next = [entry, ...widget.history].take(120).toList();
        widget.onHistoryChanged(next);
      }
    });
  }

  void _handleClearOrBackspace() {
    _feedback();
    setState(() {
      if (_engine.canClearSingle) {
        _engine.backspace();
      } else {
        _engine.resetAll();
      }
    });
  }

  void _openHistory() {
    _feedback();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, _) => HistorySheet(
          entries: widget.history,
          settings: widget.settings,
          onSelectResult: (entry) {
            setState(() => _engine.loadRawValue(entry.rawResult));
          },
          onSelectExpression: (entry) {
            final exprClean = entry.expression
                .replaceAll(' ', '')
                .replaceAll('−', '-')
                .replaceAll(
                  widget.settings.numberFormat == NumberFormatStyle.br ? '.' : ',',
                  '',
                )
                .replaceAll(
                  widget.settings.numberFormat == NumberFormatStyle.br ? ',' : '.',
                  '.',
                );
            setState(() => _engine.loadExpression(exprClean));
          },
          onToggleFavorite: (id) {
            final next = widget.history
                .map((e) => e.id == id ? e.copyWith(favorite: !e.favorite) : e)
                .toList();
            widget.onHistoryChanged(next);
            Navigator.of(ctx).pop();
            _openHistory();
          },
          onDeleteEntry: (id) {
            final next = widget.history.where((e) => e.id != id).toList();
            widget.onHistoryChanged(next);
            Navigator.of(ctx).pop();
            _openHistory();
          },
          onClearAll: () {
            widget.onHistoryChanged([]);
            _showToast('Histórico limpo');
          },
          onCopy: (val) => _copyText(val),
        ),
      ),
    );
  }

  void _openThemeStudio() {
    _feedback();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return ThemeStudioSheet(
            settings: widget.settings,
            onChanged: (next) {
              widget.onSettingsChanged(next);
              setModalState(() {});
            },
          );
        },
      ),
    );
  }

  void _openConverter() {
    _feedback();
    final initial = _engine.tryEvaluate(
          _engine.expression,
          useRadians: widget.settings.useRadians,
        ) ??
        double.tryParse(_engine.rawDisplay) ??
        100.0;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ConverterSheet(
        settings: widget.settings,
        initialValue: initial,
        onSendToCalculator: (raw) {
          setState(() => _engine.loadRawValue(raw));
          _showToast('Valor aplicado');
        },
        onCopy: (val) => _copyText(val),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    final theme = settings.theme;
    final accent = settings.accent.color;
    final decimalLabel = settings.numberFormat == NumberFormatStyle.br ? ',' : '.';
    final displayText = _engine.activeDisplayText(settings);
    final previewText = settings.livePreviewEnabled
        ? _engine.previewExpression(settings)
        : '';
    final topSubLine = _engine.justEvaluated && _engine.lastExpression.isNotEmpty
        ? '${CalcEngine.formatExpressionDisplay(_engine.lastExpression, settings)} ='
        : '';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme.isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: theme.isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            theme.isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: theme.backgroundColors.first,
        body: AmbientBackground(
          theme: theme,
          animated: settings.animatedBackground,
          glassIntensity: settings.glassIntensity,
          accentColor: accent,
          child: SafeArea(
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final totalH = constraints.maxHeight;
                    final isSci = settings.scientificMode;
                    final keypadSpacing = isSci ? 8.0 : 12.0;

                    return Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                      child: Column(
                        children: [
                          _buildTopBar(theme, accent),
                          Expanded(
                            child: _buildDisplayArea(
                              theme: theme,
                              accent: accent,
                              topSubLine: topSubLine,
                              displayText: displayText,
                              previewText: previewText,
                              maxHeight: totalH,
                            ),
                          ),
                          if (isSci) ...[
                            _buildScientificPanel(
                              theme: theme,
                              accent: accent,
                              spacing: keypadSpacing,
                              height: (totalH * 0.255).clamp(158.0, 218.0),
                            ),
                            SizedBox(height: keypadSpacing),
                          ],
                          SizedBox(
                            height: isSci
                                ? (totalH * 0.42).clamp(260.0, 360.0)
                                : (totalH * 0.54).clamp(320.0, 460.0),
                            child: _buildStandardKeypad(
                              spacing: keypadSpacing,
                              decimalLabel: decimalLabel,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                // Floating toast
                Positioned(
                  top: 62,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _toastText != null ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 220),
                      child: Center(
                        child: _toastText == null
                            ? const SizedBox.shrink()
                            : GlassSurface(
                                borderRadius: BorderRadius.circular(999),
                                blur: 18,
                                tintColor: theme.isDark ? Colors.white : Colors.black,
                                tintOpacity: theme.isDark ? 0.16 : 0.78,
                                borderColor: theme.surfaceBorder,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Text(
                                  _toastText!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(CalcThemeSpec theme, Color accent) {
    return Row(
      children: [
        _topIconPill(
          icon: Icons.history_rounded,
          tooltip: 'Histórico',
          theme: theme,
          accent: accent,
          badgeCount: widget.history.isNotEmpty ? widget.history.length : null,
          onTap: _openHistory,
        ),
        const SizedBox(width: 8),
        _topIconPill(
          icon: Icons.swap_horiz_rounded,
          tooltip: 'Conversor',
          theme: theme,
          accent: accent,
          onTap: _openConverter,
        ),
        const SizedBox(width: 8),
        _topTextPill(
          label: 'fx',
          active: widget.settings.scientificMode,
          theme: theme,
          accent: accent,
          onTap: () {
            _feedback();
            widget.onSettingsChanged(
              widget.settings.copyWith(
                scientificMode: !widget.settings.scientificMode,
              ),
            );
          },
        ),
        const Spacer(),
        if (_engine.hasMemory)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                _feedback();
                setState(() => _engine.memoryRecall());
              },
              onLongPress: () {
                _feedback(heavy: true);
                setState(() => _engine.memoryClear());
                _showToast('Memória limpa');
              },
              child: GlassSurface(
                borderRadius: BorderRadius.circular(999),
                blur: 14,
                enableBlur: theme.isGlass,
                tintColor: accent,
                tintOpacity: 0.24,
                borderColor: accent.withValues(alpha: 0.6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Text(
                  'M',
                  style: TextStyle(
                    color: theme.isDark ? Colors.white : accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        _topIconPill(
          icon: Icons.palette_outlined,
          tooltip: 'Temas',
          label: theme.isGlass ? 'Vidro' : null,
          theme: theme,
          accent: accent,
          onTap: _openThemeStudio,
        ),
      ],
    );
  }

  Widget _topIconPill({
    required IconData icon,
    required String tooltip,
    required CalcThemeSpec theme,
    required Color accent,
    required VoidCallback onTap,
    String? label,
    int? badgeCount,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: GlassSurface(
          borderRadius: BorderRadius.circular(999),
          blur: theme.isGlass ? 16 : 0,
          enableBlur: theme.isGlass,
          tintColor: theme.isDark ? Colors.white : Colors.white,
          tintOpacity: theme.isGlass
              ? (theme.isDark ? 0.11 : 0.62)
              : (theme.isDark ? 0.10 : 0.90),
          sheenOpacity: theme.isGlass ? 0.16 : 0.0,
          borderColor: theme.surfaceBorder.withValues(alpha: theme.isGlass ? 0.85 : 0.35),
          padding: EdgeInsets.symmetric(
            horizontal: label != null ? 13 : 11,
            vertical: 9,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: theme.textPrimary, size: 20),
              if (label != null) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (badgeCount != null && badgeCount > 0) ...[
                const SizedBox(width: 4),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _topTextPill({
    required String label,
    required bool active,
    required CalcThemeSpec theme,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(999),
        blur: theme.isGlass ? 16 : 0,
        enableBlur: theme.isGlass,
        tintColor: active ? accent : Colors.white,
        tintOpacity: active
            ? 0.88
            : (theme.isGlass ? (theme.isDark ? 0.11 : 0.62) : (theme.isDark ? 0.10 : 0.90)),
        sheenOpacity: theme.isGlass ? 0.16 : 0.0,
        borderColor: active ? accent : theme.surfaceBorder.withValues(alpha: 0.7),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : theme.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildDisplayArea({
    required CalcThemeSpec theme,
    required Color accent,
    required String topSubLine,
    required String displayText,
    required String previewText,
    required double maxHeight,
  }) {
    final isSci = widget.settings.scientificMode;
    final baseResultSize = isSci
        ? (maxHeight * 0.072).clamp(40.0, 62.0)
        : (maxHeight * 0.105).clamp(52.0, 82.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0).abs() > 140) {
          _feedback();
          setState(() => _engine.backspace());
        }
      },
      onTap: () {
        if (_engine.hasError) return;
        _copyText(displayText, label: 'Resultado copiado');
      },
      onLongPress: _pasteNumber,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (isSci)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    widget.settings.useRadians ? 'RAD' : 'DEG',
                    style: TextStyle(
                      color: accent,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            if (topSubLine.isNotEmpty)
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Text(
                    topSubLine,
                    maxLines: 1,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: isSci ? 18 : 22,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.3,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 2),
            SizedBox(
              width: double.infinity,
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    displayText,
                    maxLines: 1,
                    style: TextStyle(
                      color: _engine.hasError ? const Color(0xFFFF6B6B) : theme.textPrimary,
                      fontSize: _engine.hasError ? 34 : baseResultSize,
                      fontWeight: FontWeight.w300,
                      letterSpacing: -2.0,
                      height: 1.06,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 28,
              child: previewText.isNotEmpty && previewText != displayText
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '= $previewText',
                          style: TextStyle(
                            color: accent.withValues(alpha: 0.9),
                            fontSize: 20,
                            fontWeight: FontWeight.w400,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScientificPanel({
    required CalcThemeSpec theme,
    required Color accent,
    required double spacing,
    required double height,
  }) {
    Widget sci(String label, VoidCallback onTap, {bool active = false}) => Expanded(
          child: CalcButton(
            label: label,
            role: CalcButtonRole.scientific,
            settings: widget.settings,
            isActive: active,
            onTap: () {
              _feedback();
              setState(onTap);
            },
          ),
        );

    final row1 = <Widget>[
      sci('2ⁿᵈ', () => _secondMode = !_secondMode, active: _secondMode),
      SizedBox(width: spacing),
      sci('(', () => _engine.inputParen('(')),
      SizedBox(width: spacing),
      sci(')', () => _engine.inputParen(')')),
      SizedBox(width: spacing),
      sci('MC', () {
        _engine.memoryClear();
        _showToast('Memória limpa');
      }),
      SizedBox(width: spacing),
      sci('M+', () {
        _engine.memoryAdd(widget.settings.useRadians);
        _showToast('Somado à memória');
      }),
      SizedBox(width: spacing),
      sci('M−', () {
        _engine.memorySub(widget.settings.useRadians);
        _showToast('Subtraído da memória');
      }),
    ];

    final row2 = <Widget>[
      sci(
        widget.settings.useRadians ? 'Rad' : 'Deg',
        () => widget.onSettingsChanged(
          widget.settings.copyWith(useRadians: !widget.settings.useRadians),
        ),
        active: widget.settings.useRadians,
      ),
      SizedBox(width: spacing),
      sci(_secondMode ? 'sin⁻¹' : 'sin', () => _engine.inputFunction(_secondMode ? 'asin(' : 'sin(')),
      SizedBox(width: spacing),
      sci(_secondMode ? 'cos⁻¹' : 'cos', () => _engine.inputFunction(_secondMode ? 'acos(' : 'cos(')),
      SizedBox(width: spacing),
      sci(_secondMode ? 'tan⁻¹' : 'tan', () => _engine.inputFunction(_secondMode ? 'atan(' : 'tan(')),
      SizedBox(width: spacing),
      sci('ln', () => _engine.inputFunction('ln(')),
      SizedBox(width: spacing),
      sci('log₁₀', () => _engine.inputFunction('log(')),
    ];

    final row3 = <Widget>[
      sci('MR', () => _engine.memoryRecall(), active: _engine.hasMemory),
      SizedBox(width: spacing),
      sci(_secondMode ? 'sinh' : 'x²', () {
        if (_secondMode) {
          _engine.inputFunction('sinh(');
        } else {
          _engine.inputSuffix('^2');
        }
      }),
      SizedBox(width: spacing),
      sci(_secondMode ? 'cosh' : 'x³', () {
        if (_secondMode) {
          _engine.inputFunction('cosh(');
        } else {
          _engine.inputSuffix('^3');
        }
      }),
      SizedBox(width: spacing),
      sci(_secondMode ? 'tanh' : 'xʸ', () {
        if (_secondMode) {
          _engine.inputFunction('tanh(');
        } else {
          _engine.inputOperator('^');
        }
      }),
      SizedBox(width: spacing),
      sci(_secondMode ? 'eˣ' : '√x', () => _engine.inputFunction(_secondMode ? 'e^(' : '√(')),
      SizedBox(width: spacing),
      sci(_secondMode ? '10ˣ' : '∛x', () => _engine.inputFunction(_secondMode ? '10^(' : '∛(')),
    ];

    final row4 = <Widget>[
      sci('1/x', () => _engine.inputReciprocal()),
      SizedBox(width: spacing),
      sci('x!', () => _engine.inputSuffix('!')),
      SizedBox(width: spacing),
      sci('π', () => _engine.inputConstant('π')),
      SizedBox(width: spacing),
      sci('e', () => _engine.inputConstant('e')),
      SizedBox(width: spacing),
      sci('EE', () => _engine.inputEE()),
      SizedBox(width: spacing),
      sci('Rand', () => _engine.inputRandom()),
    ];

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: row1)),
          SizedBox(height: spacing),
          Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: row2)),
          SizedBox(height: spacing),
          Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: row3)),
          SizedBox(height: spacing),
          Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: row4)),
        ],
      ),
    );
  }

  Widget _buildStandardKeypad({
    required double spacing,
    required String decimalLabel,
  }) {
    final activeOp = _activeTrailingOp;

    Widget digit(String d) => Expanded(
          child: CalcButton(
            label: d,
            role: CalcButtonRole.digit,
            settings: widget.settings,
            onTap: () {
              _feedback();
              setState(() => _engine.inputDigit(d));
            },
          ),
        );

    Widget op(String label, String token) => Expanded(
          child: CalcButton(
            label: label,
            role: CalcButtonRole.operator,
            isActive: activeOp == token,
            settings: widget.settings,
            onTap: () {
              _feedback();
              setState(() => _engine.inputOperator(token));
            },
          ),
        );

    return Column(
      children: [
        // Row 1: AC/⌫, ±, %, ÷
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CalcButton(
                  label: _engine.canClearSingle ? '⌫' : 'AC',
                  icon: _engine.canClearSingle ? Icons.backspace_outlined : null,
                  role: CalcButtonRole.function,
                  settings: widget.settings,
                  onTap: _handleClearOrBackspace,
                  onLongPress: () {
                    _feedback(heavy: true);
                    setState(() => _engine.resetAll());
                    _showToast('Tudo limpo');
                  },
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalcButton(
                  label: '⁺/₋',
                  role: CalcButtonRole.function,
                  settings: widget.settings,
                  onTap: () {
                    _feedback();
                    setState(() => _engine.toggleSign());
                  },
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalcButton(
                  label: '%',
                  role: CalcButtonRole.function,
                  settings: widget.settings,
                  onTap: () {
                    _feedback();
                    setState(() => _engine.inputPercent());
                  },
                ),
              ),
              SizedBox(width: spacing),
              op('÷', '÷'),
            ],
          ),
        ),
        SizedBox(height: spacing),
        // Row 2: 7 8 9 ×
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              digit('7'),
              SizedBox(width: spacing),
              digit('8'),
              SizedBox(width: spacing),
              digit('9'),
              SizedBox(width: spacing),
              op('×', '×'),
            ],
          ),
        ),
        SizedBox(height: spacing),
        // Row 3: 4 5 6 −
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              digit('4'),
              SizedBox(width: spacing),
              digit('5'),
              SizedBox(width: spacing),
              digit('6'),
              SizedBox(width: spacing),
              op('−', '-'),
            ],
          ),
        ),
        SizedBox(height: spacing),
        // Row 4: 1 2 3 +
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              digit('1'),
              SizedBox(width: spacing),
              digit('2'),
              SizedBox(width: spacing),
              digit('3'),
              SizedBox(width: spacing),
              op('+', '+'),
            ],
          ),
        ),
        SizedBox(height: spacing),
        // Row 5: 0 (wide), decimal, =
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 2,
                child: CalcButton(
                  label: '0',
                  role: CalcButtonRole.digit,
                  alignLeft: true,
                  settings: widget.settings,
                  onTap: () {
                    _feedback();
                    setState(() => _engine.inputDigit('0'));
                  },
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalcButton(
                  label: decimalLabel,
                  role: CalcButtonRole.digit,
                  settings: widget.settings,
                  onTap: () {
                    _feedback();
                    setState(() => _engine.inputDecimal());
                  },
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: CalcButton(
                  label: '=',
                  role: CalcButtonRole.equals,
                  settings: widget.settings,
                  onTap: _handleEquals,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
