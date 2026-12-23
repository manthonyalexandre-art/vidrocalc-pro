import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/calc_theme.dart';

class ThemeStudioSheet extends StatelessWidget {
  const ThemeStudioSheet({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final CalcSettings settings;
  final ValueChanged<CalcSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = settings.theme;
    final accent = settings.accent.color;
    final cardBg = theme.isDark
        ? Colors.white.withValues(alpha: 0.065)
        : Colors.black.withValues(alpha: 0.04);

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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estúdio de Temas',
                              style: TextStyle(
                                color: theme.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              'Personalize vidro, cores, formato e ajustes',
                              style: TextStyle(
                                color: theme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: theme.textPrimary),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    children: [
                      _sectionTitle('TEMAS', theme),
                      const SizedBox(height: 10),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: kCalcThemes.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.55,
                        ),
                        itemBuilder: (context, idx) {
                          final item = kCalcThemes[idx];
                          final selected = item.id == settings.themeId;
                          final itemAccent = findAccentById(item.operatorDefaultAccent).color;
                          return GestureDetector(
                            onTap: () {
                              onChanged(settings.copyWith(
                                themeId: item.id,
                                accentId: item.operatorDefaultAccent,
                              ));
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: item.backgroundColors.length >= 2
                                      ? item.backgroundColors
                                      : [item.backgroundColors.first, item.backgroundColors.first],
                                ),
                                border: Border.all(
                                  color: selected ? accent : item.surfaceBorder,
                                  width: selected ? 2.2 : 1.0,
                                ),
                                boxShadow: selected
                                    ? [
                                        BoxShadow(
                                          color: accent.withValues(alpha: 0.28),
                                          blurRadius: 14,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              padding: const EdgeInsets.all(12),
                              child: Stack(
                                children: [
                                  if (item.isGlass)
                                    Positioned(
                                      right: -6,
                                      top: -8,
                                      child: Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(
                                            colors: [
                                              item.orbColors.first.withValues(alpha: 0.65),
                                              item.orbColors.first.withValues(alpha: 0.0),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          _miniDot(item.digitSurface.withValues(alpha: item.isGlass ? 0.3 : 1.0), item.surfaceBorder),
                                          const SizedBox(width: 4),
                                          _miniDot(item.functionSurface.withValues(alpha: item.isGlass ? 0.35 : 1.0), item.surfaceBorder),
                                          const SizedBox(width: 4),
                                          _miniDot(itemAccent, Colors.white.withValues(alpha: 0.3)),
                                          const Spacer(),
                                          if (selected)
                                            Icon(Icons.check_circle_rounded, color: accent, size: 18),
                                        ],
                                      ),
                                      const Spacer(),
                                      if (item.recommended)
                                        Container(
                                          margin: const EdgeInsets.only(bottom: 4),
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: itemAccent.withValues(alpha: 0.24),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(
                                              color: itemAccent.withValues(alpha: 0.5),
                                              width: 0.7,
                                            ),
                                          ),
                                          child: Text(
                                            'RECOMENDADO',
                                            style: TextStyle(
                                              color: item.isDark ? Colors.white : item.textPrimary,
                                              fontSize: 8.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.6,
                                            ),
                                          ),
                                        ),
                                      Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: item.textPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        item.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: item.textSecondary,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 22),
                      _sectionTitle('COR DE DESTAQUE', theme),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 46,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: kAccentPresets.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, idx) {
                            final p = kAccentPresets[idx];
                            final selected = p.id == settings.accentId;
                            return GestureDetector(
                              onTap: () => onChanged(settings.copyWith(accentId: p.id)),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [p.lightTint, p.color],
                                  ),
                                  border: Border.all(
                                    color: selected ? theme.textPrimary : Colors.white.withValues(alpha: 0.25),
                                    width: selected ? 2.5 : 1.0,
                                  ),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: p.color.withValues(alpha: 0.45),
                                            blurRadius: 12,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: selected
                                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                      _sectionTitle('INTENSIDADE DO VIDRO', theme),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                                Text(
                                  'Efeito fosco & brilho',
                                  style: TextStyle(color: theme.textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  '${(settings.glassIntensity * 100).round()}%',
                                  style: TextStyle(color: accent, fontSize: 14, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            Slider(
                              value: settings.glassIntensity,
                              min: 0.15,
                              max: 1.0,
                              activeColor: accent,
                              inactiveColor: theme.textSecondary.withValues(alpha: 0.25),
                              onChanged: (v) => onChanged(settings.copyWith(glassIntensity: v)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _sectionTitle('FORMATO DOS BOTÕES', theme),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _shapeOption(
                            label: 'Círculo',
                            style: ButtonShapeStyle.circle,
                            radius: 18,
                            theme: theme,
                            accent: accent,
                            cardBg: cardBg,
                          ),
                          const SizedBox(width: 10),
                          _shapeOption(
                            label: 'Squircle',
                            style: ButtonShapeStyle.squircle,
                            radius: 10,
                            theme: theme,
                            accent: accent,
                            cardBg: cardBg,
                          ),
                          const SizedBox(width: 10),
                          _shapeOption(
                            label: 'Pílula',
                            style: ButtonShapeStyle.pill,
                            radius: 14,
                            theme: theme,
                            accent: accent,
                            cardBg: cardBg,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _sectionTitle('FORMATO NUMÉRICO', theme),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _pillChoice(
                              title: 'Brasil (BR)',
                              subtitle: '1.234,56',
                              selected: settings.numberFormat == NumberFormatStyle.br,
                              theme: theme,
                              accent: accent,
                              cardBg: cardBg,
                              onTap: () => onChanged(
                                settings.copyWith(numberFormat: NumberFormatStyle.br),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _pillChoice(
                              title: 'Internacional',
                              subtitle: '1,234.56',
                              selected: settings.numberFormat == NumberFormatStyle.us,
                              theme: theme,
                              accent: accent,
                              cardBg: cardBg,
                              onTap: () => onChanged(
                                settings.copyWith(numberFormat: NumberFormatStyle.us),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _sectionTitle('CASAS DECIMAIS', theme),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final dp in [-1, 0, 2, 4, 6]) ...[
                            Expanded(
                              child: GestureDetector(
                                onTap: () => onChanged(settings.copyWith(decimalPlaces: dp)),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: settings.decimalPlaces == dp
                                        ? accent.withValues(alpha: 0.22)
                                        : cardBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: settings.decimalPlaces == dp
                                          ? accent
                                          : theme.surfaceBorder.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    dp == -1 ? 'Auto' : '$dp',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: settings.decimalPlaces == dp ? accent : theme.textPrimary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (dp != 6) const SizedBox(width: 6),
                          ],
                        ],
                      ),
                      const SizedBox(height: 22),
                      _sectionTitle('EXPERIÊNCIA', theme),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.surfaceBorder.withValues(alpha: 0.4)),
                        ),
                        child: Column(
                          children: [
                            _switchRow(
                              title: 'Fundo animado',
                              subtitle: 'Brilho líquido suave atrás do vidro',
                              value: settings.animatedBackground,
                              theme: theme,
                              accent: accent,
                              onChanged: (v) => onChanged(settings.copyWith(animatedBackground: v)),
                            ),
                            _divider(theme),
                            _switchRow(
                              title: 'Prévia em tempo real',
                              subtitle: 'Mostra o resultado enquanto digita',
                              value: settings.livePreviewEnabled,
                              theme: theme,
                              accent: accent,
                              onChanged: (v) => onChanged(settings.copyWith(livePreviewEnabled: v)),
                            ),
                            _divider(theme),
                            _switchRow(
                              title: 'Vibração tátil',
                              subtitle: 'Resposta suave ao tocar teclas',
                              value: settings.hapticsEnabled,
                              theme: theme,
                              accent: accent,
                              onChanged: (v) => onChanged(settings.copyWith(hapticsEnabled: v)),
                            ),
                            _divider(theme),
                            _switchRow(
                              title: 'Som de clique',
                              subtitle: 'Efeito sonoro discreto do sistema',
                              value: settings.soundEnabled,
                              theme: theme,
                              accent: accent,
                              onChanged: (v) => onChanged(settings.copyWith(soundEnabled: v)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text, CalcThemeSpec theme) => Text(
        text,
        style: TextStyle(
          color: theme.textSecondary,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      );

  Widget _miniDot(Color fill, Color border) => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(color: border, width: 0.8),
        ),
      );

  Widget _shapeOption({
    required String label,
    required ButtonShapeStyle style,
    required double radius,
    required CalcThemeSpec theme,
    required Color accent,
    required Color cardBg,
  }) {
    final selected = settings.buttonShape == style;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(settings.copyWith(buttonShape: style)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.2) : cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? accent : theme.surfaceBorder.withValues(alpha: 0.4),
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: style == ButtonShapeStyle.pill ? 44 : 30,
                height: 26,
                decoration: BoxDecoration(
                  color: selected ? accent : theme.textSecondary.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(radius),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? accent : theme.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillChoice({
    required String title,
    required String subtitle,
    required bool selected,
    required CalcThemeSpec theme,
    required Color accent,
    required Color cardBg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.2) : cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? accent : theme.surfaceBorder.withValues(alpha: 0.4),
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: selected ? accent : theme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: theme.textSecondary,
                fontSize: 12,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider(CalcThemeSpec theme) => Divider(
        height: 1,
        indent: 16,
        endIndent: 16,
        color: theme.surfaceBorder.withValues(alpha: 0.35),
      );

  Widget _switchRow({
    required String title,
    required String subtitle,
    required bool value,
    required CalcThemeSpec theme,
    required Color accent,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: accent,
            inactiveTrackColor: theme.textSecondary.withValues(alpha: 0.25),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
