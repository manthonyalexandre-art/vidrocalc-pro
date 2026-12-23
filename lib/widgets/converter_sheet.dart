import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../engine/calc_engine.dart';
import '../engine/unit_converter.dart';
import '../theme/calc_theme.dart';

class ConverterSheet extends StatefulWidget {
  const ConverterSheet({
    super.key,
    required this.settings,
    required this.initialValue,
    required this.onSendToCalculator,
    required this.onCopy,
  });

  final CalcSettings settings;
  final double initialValue;
  final ValueChanged<String> onSendToCalculator;
  final ValueChanged<String> onCopy;

  @override
  State<ConverterSheet> createState() => _ConverterSheetState();
}

class _ConverterSheetState extends State<ConverterSheet> {
  int _tabIndex = 0; // 0 = Conversor, 1 = Desconto & Gorjeta
  int _categoryIndex = 0;
  int _fromIndex = 1; // USD default for currency
  int _toIndex = 0; // BRL default for currency

  late TextEditingController _amountCtrl;
  late TextEditingController _billCtrl;
  double _discountPct = 0;
  double _tipPct = 10;
  int _people = 1;

  @override
  void initState() {
    super.initState();
    final init = widget.initialValue == 0 ? 100.0 : widget.initialValue.abs();
    final initialText = init == init.roundToDouble()
        ? init.toInt().toString()
        : init.toStringAsFixed(2);
    _amountCtrl = TextEditingController(text: initialText);
    _billCtrl = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _billCtrl.dispose();
    super.dispose();
  }

  double _parseInput(String s) {
    final normalized = s.replaceAll(' ', '').replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }

  String _formatOut(double value) {
    if (!value.isFinite) return '0';
    final raw = value.abs() >= 1e12 || (value.abs() > 0 && value.abs() < 1e-6)
        ? value.toStringAsExponential(5)
        : value.toStringAsPrecision(8).replaceAll(RegExp(r'\.?0+$'), '');
    final tempSettings = widget.settings.copyWith(decimalPlaces: -1);
    return CalcEngine.formatNumber(raw, tempSettings);
  }

  String _formatMoney(double v) {
    final tempSettings = widget.settings.copyWith(decimalPlaces: 2);
    return 'R\$ ${CalcEngine.formatNumber(v.toStringAsFixed(2), tempSettings)}';
  }

  void _selectCategory(int idx) {
    setState(() {
      _categoryIndex = idx;
      if (idx == 0) {
        _fromIndex = 1;
        _toIndex = 0;
      } else {
        _fromIndex = 0;
        _toIndex = kUnitCategories[idx].units.length > 2 ? 2 : 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.settings.theme;
    final accent = widget.settings.accent.color;
    final cardBg = theme.isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.045);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: theme.sheetSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border(top: BorderSide(color: theme.surfaceBorder, width: 1)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textSecondary.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ferramentas',
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: theme.textPrimary),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        _tabBtn('Conversor', 0, theme, accent),
                        _tabBtn('Desconto & Gorjeta', 1, theme, accent),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _tabIndex == 0
                      ? _buildConverterBody(theme, accent, cardBg)
                      : _buildTipDiscountBody(theme, accent, cardBg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabBtn(String label, int index, CalcThemeSpec theme, Color accent) {
    final active = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.white : theme.textSecondary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConverterBody(CalcThemeSpec theme, Color accent, Color cardBg) {
    final category = kUnitCategories[_categoryIndex];
    final fromUnit = category.units[_fromIndex.clamp(0, category.units.length - 1)];
    final toUnit = category.units[_toIndex.clamp(0, category.units.length - 1)];
    final inputVal = _parseInput(_amountCtrl.text);
    final converted = convertUnitValue(
      category: category,
      from: fromUnit,
      to: toUnit,
      value: inputVal,
    );
    final formattedResult = _formatOut(converted);
    final rawResultStr = converted.isFinite
        ? converted.toStringAsPrecision(10).replaceAll(RegExp(r'\.?0+$'), '')
        : '0';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kUnitCategories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final cat = kUnitCategories[idx];
              final selected = idx == _categoryIndex;
              return GestureDetector(
                onTap: () => _selectCategory(idx),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? accent.withValues(alpha: 0.22) : cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? accent : theme.surfaceBorder.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    cat.name,
                    style: TextStyle(
                      color: selected ? accent : theme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (category.note != null) ...[
          const SizedBox(height: 10),
          Text(
            category.note!,
            style: TextStyle(color: theme.textSecondary, fontSize: 11.5),
          ),
        ],
        const SizedBox(height: 14),
        // FROM card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.surfaceBorder.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('DE', style: TextStyle(color: theme.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                  const Spacer(),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _fromIndex.clamp(0, category.units.length - 1),
                      dropdownColor: theme.isDark ? const Color(0xFF141D2B) : Colors.white,
                      style: TextStyle(color: accent, fontSize: 14, fontWeight: FontWeight.w600),
                      iconEnabledColor: accent,
                      items: [
                        for (var i = 0; i < category.units.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text('${category.units[i].name} (${category.units[i].symbol})'),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _fromIndex = v);
                      },
                    ),
                  ),
                ],
              ),
              TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                onChanged: (_) => setState(() {}),
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  suffixText: fromUnit.symbol,
                  suffixStyle: TextStyle(color: theme.textSecondary, fontSize: 18),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  final tmp = _fromIndex;
                  _fromIndex = _toIndex;
                  _toIndex = tmp;
                });
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 12),
                  ],
                ),
                child: const Icon(Icons.swap_vert_rounded, color: Colors.white),
              ),
            ),
          ),
        ),
        // TO card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('PARA', style: TextStyle(color: theme.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                  const Spacer(),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _toIndex.clamp(0, category.units.length - 1),
                      dropdownColor: theme.isDark ? const Color(0xFF141D2B) : Colors.white,
                      style: TextStyle(color: accent, fontSize: 14, fontWeight: FontWeight.w600),
                      iconEnabledColor: accent,
                      items: [
                        for (var i = 0; i < category.units.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text('${category.units[i].name} (${category.units[i].symbol})'),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _toIndex = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formattedResult,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    toUnit.symbol,
                    style: TextStyle(color: accent, fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in ['1', '10', '50', '100', '500', '1000'])
              GestureDetector(
                onTap: () {
                  _amountCtrl.text = preset;
                  setState(() {});
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.surfaceBorder.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    preset,
                    style: TextStyle(color: theme.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => widget.onCopy('$formattedResult ${toUnit.symbol}'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: theme.surfaceBorder),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: Icon(Icons.copy_rounded, size: 18, color: theme.textPrimary),
                label: Text('Copiar', style: TextStyle(color: theme.textPrimary)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  widget.onSendToCalculator(rawResultStr);
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.calculate_outlined, size: 18),
                label: const Text('Usar no cálculo'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTipDiscountBody(CalcThemeSpec theme, Color accent, Color cardBg) {
    final base = _parseInput(_billCtrl.text);
    final discountVal = base * (_discountPct / 100.0);
    final afterDiscount = base - discountVal;
    final tipVal = afterDiscount * (_tipPct / 100.0);
    final total = afterDiscount + tipVal;
    final perPerson = total / _people;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.surfaceBorder.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('VALOR ORIGINAL', style: TextStyle(color: theme.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
              TextField(
                controller: _billCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: theme.textPrimary, fontSize: 32, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  prefixText: 'R\$ ',
                  prefixStyle: TextStyle(color: theme.textSecondary, fontSize: 22),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _sliderCard(
          label: 'Desconto',
          valueLabel: '${_discountPct.round()}%',
          value: _discountPct,
          min: 0,
          max: 80,
          divisions: 16,
          theme: theme,
          accent: accent,
          cardBg: cardBg,
          onChanged: (v) => setState(() => _discountPct = v),
        ),
        const SizedBox(height: 12),
        _sliderCard(
          label: 'Gorjeta / Serviço',
          valueLabel: '${_tipPct.round()}%',
          value: _tipPct,
          min: 0,
          max: 30,
          divisions: 30,
          theme: theme,
          accent: accent,
          cardBg: cardBg,
          onChanged: (v) => setState(() => _tipPct = v),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.surfaceBorder.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Text('Dividir conta', style: TextStyle(color: theme.textPrimary, fontSize: 15, fontWeight: FontWeight.w500)),
              const Spacer(),
              IconButton(
                onPressed: _people > 1 ? () => setState(() => _people--) : null,
                icon: Icon(Icons.remove_circle_outline_rounded, color: accent),
              ),
              Text(
                '$_people',
                style: TextStyle(color: theme.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              IconButton(
                onPressed: _people < 30 ? () => setState(() => _people++) : null,
                icon: Icon(Icons.add_circle_outline_rounded, color: accent),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
          ),
          child: Column(
            children: [
              _summaryLine('Economia (desconto)', '− ${_formatMoney(discountVal)}', theme),
              const SizedBox(height: 6),
              _summaryLine('Gorjeta', '+ ${_formatMoney(tipVal)}', theme),
              Divider(height: 22, color: theme.surfaceBorder.withValues(alpha: 0.4)),
              _summaryLine('Total final', _formatMoney(total), theme, bold: true, accent: accent),
              if (_people > 1) ...[
                const SizedBox(height: 8),
                _summaryLine('Por pessoa ($_people×)', _formatMoney(perPerson), theme, bold: true),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () {
            widget.onSendToCalculator(perPerson.toStringAsFixed(2));
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          icon: const Icon(Icons.calculate_outlined, size: 18),
          label: Text(_people > 1 ? 'Enviar valor por pessoa' : 'Enviar total para calculadora'),
        ),
      ],
    );
  }

  Widget _sliderCard({
    required String label,
    required String valueLabel,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required CalcThemeSpec theme,
    required Color accent,
    required Color cardBg,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.surfaceBorder.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(color: theme.textPrimary, fontSize: 14.5, fontWeight: FontWeight.w500)),
              Text(valueLabel, style: TextStyle(color: accent, fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: accent,
            inactiveColor: theme.textSecondary.withValues(alpha: 0.25),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _summaryLine(String k, String v, CalcThemeSpec theme, {bool bold = false, Color? accent}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          k,
          style: TextStyle(
            color: bold ? theme.textPrimary : theme.textSecondary,
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          v,
          style: TextStyle(
            color: accent ?? theme.textPrimary,
            fontSize: bold ? 20 : 14,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
