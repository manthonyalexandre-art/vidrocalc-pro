import 'package:material_ui/material_ui.dart';

enum ButtonShapeStyle { circle, squircle, pill }

enum NumberFormatStyle { br, us }

class AccentPreset {
  const AccentPreset({
    required this.id,
    required this.name,
    required this.color,
    required this.lightTint,
  });

  final String id;
  final String name;
  final Color color;
  final Color lightTint;
}

const List<AccentPreset> kAccentPresets = [
  AccentPreset(
    id: 'amber',
    name: 'Laranja iOS',
    color: Color(0xFFFF9F0A),
    lightTint: Color(0xFFFFC15E),
  ),
  AccentPreset(
    id: 'sapphire',
    name: 'Azul Safira',
    color: Color(0xFF0A84FF),
    lightTint: Color(0xFF64B5FF),
  ),
  AccentPreset(
    id: 'emerald',
    name: 'Esmeralda',
    color: Color(0xFF10B981),
    lightTint: Color(0xFF6EE7B7),
  ),
  AccentPreset(
    id: 'coral',
    name: 'Coral',
    color: Color(0xFFFF5E5B),
    lightTint: Color(0xFFFF9997),
  ),
  AccentPreset(
    id: 'cyan',
    name: 'Ciano Gelo',
    color: Color(0xFF06B6D4),
    lightTint: Color(0xFF67E8F9),
  ),
  AccentPreset(
    id: 'gold',
    name: 'Ouro',
    color: Color(0xFFD99B26),
    lightTint: Color(0xFFF3CA6C),
  ),
  AccentPreset(
    id: 'silver',
    name: 'Titânio',
    color: Color(0xFF94A3B8),
    lightTint: Color(0xFFCBD5E1),
  ),
];

class CalcThemeSpec {
  const CalcThemeSpec({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.isDark,
    required this.isGlass,
    required this.recommended,
    required this.backgroundColors,
    required this.orbColors,
    required this.textPrimary,
    required this.textSecondary,
    required this.digitSurface,
    required this.digitText,
    required this.functionSurface,
    required this.functionText,
    required this.sciSurface,
    required this.sciText,
    required this.operatorDefaultAccent,
    required this.surfaceBorder,
    required this.sheetSurface,
    required this.defaultBlur,
    required this.buttonAlpha,
    required this.sheenAlpha,
  });

  final String id;
  final String name;
  final String subtitle;
  final bool isDark;
  final bool isGlass;
  final bool recommended;
  final List<Color> backgroundColors;
  final List<Color> orbColors;
  final Color textPrimary;
  final Color textSecondary;
  final Color digitSurface;
  final Color digitText;
  final Color functionSurface;
  final Color functionText;
  final Color sciSurface;
  final Color sciText;
  final String operatorDefaultAccent;
  final Color surfaceBorder;
  final Color sheetSurface;
  final double defaultBlur;
  final double buttonAlpha;
  final double sheenAlpha;
}

const List<CalcThemeSpec> kCalcThemes = [
  CalcThemeSpec(
    id: 'liquid_glass',
    name: 'Vidro Líquido',
    subtitle: 'Recomendado · Cristal translúcido',
    isDark: true,
    isGlass: true,
    recommended: true,
    backgroundColors: [
      Color(0xFF070C14),
      Color(0xFF0C1626),
      Color(0xFF090F18),
    ],
    orbColors: [
      Color(0xFF1D4ED8),
      Color(0xFF0E7490),
      Color(0xFFD97706),
    ],
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xB3CBD5E1),
    digitSurface: Color(0xFFFFFFFF),
    digitText: Color(0xFFF8FAFC),
    functionSurface: Color(0xFFCBD5E1),
    functionText: Color(0xFFF8FAFC),
    sciSurface: Color(0xFF94A3B8),
    sciText: Color(0xFFE2E8F0),
    operatorDefaultAccent: 'amber',
    surfaceBorder: Color(0x40FFFFFF),
    sheetSurface: Color(0xCC0D1624),
    defaultBlur: 20,
    buttonAlpha: 0.14,
    sheenAlpha: 0.22,
  ),
  CalcThemeSpec(
    id: 'ios_dark',
    name: 'iOS Escuro',
    subtitle: 'OLED clássico do iPhone',
    isDark: true,
    isGlass: false,
    recommended: false,
    backgroundColors: [Color(0xFF000000), Color(0xFF000000)],
    orbColors: [Color(0xFF000000), Color(0xFF000000), Color(0xFF000000)],
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF8E8E93),
    digitSurface: Color(0xFF333333),
    digitText: Color(0xFFFFFFFF),
    functionSurface: Color(0xFFA5A5A5),
    functionText: Color(0xFF000000),
    sciSurface: Color(0xFF1C1C1E),
    sciText: Color(0xFFFFFFFF),
    operatorDefaultAccent: 'amber',
    surfaceBorder: Color(0x14FFFFFF),
    sheetSurface: Color(0xF5141416),
    defaultBlur: 0,
    buttonAlpha: 1.0,
    sheenAlpha: 0.0,
  ),
  CalcThemeSpec(
    id: 'ios_light',
    name: 'iOS Claro',
    subtitle: 'Minimalismo limpo de dia',
    isDark: false,
    isGlass: false,
    recommended: false,
    backgroundColors: [Color(0xFFF2F2F7), Color(0xFFF9F9FB)],
    orbColors: [Color(0xFFF2F2F7), Color(0xFFF2F2F7), Color(0xFFF2F2F7)],
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    digitSurface: Color(0xFFFFFFFF),
    digitText: Color(0xFF0F172A),
    functionSurface: Color(0xFFD1D5DB),
    functionText: Color(0xFF111827),
    sciSurface: Color(0xFFE5E7EB),
    sciText: Color(0xFF1F2937),
    operatorDefaultAccent: 'amber',
    surfaceBorder: Color(0x14000000),
    sheetSurface: Color(0xF5FFFFFF),
    defaultBlur: 0,
    buttonAlpha: 1.0,
    sheenAlpha: 0.0,
  ),
  CalcThemeSpec(
    id: 'ice_glass',
    name: 'Vidro Gelo',
    subtitle: 'Cristal claro perolado',
    isDark: false,
    isGlass: true,
    recommended: true,
    backgroundColors: [
      Color(0xFFE8F1F8),
      Color(0xFFF4F7FB),
      Color(0xFFE0ECF5),
    ],
    orbColors: [
      Color(0xFF60A5FA),
      Color(0xFF38BDF8),
      Color(0xFFFBBF24),
    ],
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    digitSurface: Color(0xFFFFFFFF),
    digitText: Color(0xFF0F172A),
    functionSurface: Color(0xFF94A3B8),
    functionText: Color(0xFF0F172A),
    sciSurface: Color(0xFFCBD5E1),
    sciText: Color(0xFF1E293B),
    operatorDefaultAccent: 'sapphire',
    surfaceBorder: Color(0xB3FFFFFF),
    sheetSurface: Color(0xD9F8FAFC),
    defaultBlur: 22,
    buttonAlpha: 0.56,
    sheenAlpha: 0.55,
  ),
  CalcThemeSpec(
    id: 'titanium',
    name: 'Titânio Pro',
    subtitle: 'Acabamento metálico natural',
    isDark: true,
    isGlass: true,
    recommended: false,
    backgroundColors: [
      Color(0xFF121110),
      Color(0xFF1F1D1B),
      Color(0xFF141312),
    ],
    orbColors: [
      Color(0xFF78716C),
      Color(0xFF57534E),
      Color(0xFFB45309),
    ],
    textPrimary: Color(0xFFFAF9F7),
    textSecondary: Color(0xFFA8A29E),
    digitSurface: Color(0xFFE7E5E4),
    digitText: Color(0xFFFAF9F7),
    functionSurface: Color(0xFFD6D3D1),
    functionText: Color(0xFFFAF9F7),
    sciSurface: Color(0xFFA8A29E),
    sciText: Color(0xFFE7E5E4),
    operatorDefaultAccent: 'gold',
    surfaceBorder: Color(0x36FFFFFF),
    sheetSurface: Color(0xDC1A1918),
    defaultBlur: 16,
    buttonAlpha: 0.14,
    sheenAlpha: 0.18,
  ),
  CalcThemeSpec(
    id: 'emerald_aurora',
    name: 'Esmeralda',
    subtitle: 'Vidro profundo com brilho jade',
    isDark: true,
    isGlass: true,
    recommended: false,
    backgroundColors: [
      Color(0xFF041410),
      Color(0xFF06231C),
      Color(0xFF04120F),
    ],
    orbColors: [
      Color(0xFF059669),
      Color(0xFF0D9488),
      Color(0xFF10B981),
    ],
    textPrimary: Color(0xFFECFDF5),
    textSecondary: Color(0x99A7F3D0),
    digitSurface: Color(0xFFD1FAE5),
    digitText: Color(0xFFECFDF5),
    functionSurface: Color(0xFF6EE7B7),
    functionText: Color(0xFFECFDF5),
    sciSurface: Color(0xFF34D399),
    sciText: Color(0xFFD1FAE5),
    operatorDefaultAccent: 'emerald',
    surfaceBorder: Color(0x38A7F3D0),
    sheetSurface: Color(0xD6061F19),
    defaultBlur: 22,
    buttonAlpha: 0.13,
    sheenAlpha: 0.20,
  ),
  CalcThemeSpec(
    id: 'sunset_amber',
    name: 'Âmbar Dusk',
    subtitle: 'Vidro quente entardecer',
    isDark: true,
    isGlass: true,
    recommended: false,
    backgroundColors: [
      Color(0xFF160B09),
      Color(0xFF28120D),
      Color(0xFF14090A),
    ],
    orbColors: [
      Color(0xFFEA580C),
      Color(0xFFD97706),
      Color(0xFFE11D48),
    ],
    textPrimary: Color(0xFFFFF7ED),
    textSecondary: Color(0x99FED7AA),
    digitSurface: Color(0xFFFFEDD5),
    digitText: Color(0xFFFFF7ED),
    functionSurface: Color(0xFFFDBA74),
    functionText: Color(0xFFFFF7ED),
    sciSurface: Color(0xFFFB923C),
    sciText: Color(0xFFFFEDD5),
    operatorDefaultAccent: 'coral',
    surfaceBorder: Color(0x38FED7AA),
    sheetSurface: Color(0xD820100C),
    defaultBlur: 20,
    buttonAlpha: 0.13,
    sheenAlpha: 0.22,
  ),
  CalcThemeSpec(
    id: 'sapphire_night',
    name: 'Safira',
    subtitle: 'Vidro oceânico noturno',
    isDark: true,
    isGlass: true,
    recommended: false,
    backgroundColors: [
      Color(0xFF040D1E),
      Color(0xFF081A38),
      Color(0xFF040B18),
    ],
    orbColors: [
      Color(0xFF2563EB),
      Color(0xFF0284C7),
      Color(0xFF06B6D4),
    ],
    textPrimary: Color(0xFFF0F9FF),
    textSecondary: Color(0x99BAE6FD),
    digitSurface: Color(0xFFE0F2FE),
    digitText: Color(0xFFF0F9FF),
    functionSurface: Color(0xFF7DD3FC),
    functionText: Color(0xFFF0F9FF),
    sciSurface: Color(0xFF38BDF8),
    sciText: Color(0xFFE0F2FE),
    operatorDefaultAccent: 'cyan',
    surfaceBorder: Color(0x38BAE6FD),
    sheetSurface: Color(0xD6081730),
    defaultBlur: 22,
    buttonAlpha: 0.14,
    sheenAlpha: 0.22,
  ),
];

CalcThemeSpec findThemeById(String id) {
  for (final theme in kCalcThemes) {
    if (theme.id == id) return theme;
  }
  return kCalcThemes.first;
}

AccentPreset findAccentById(String id) {
  for (final preset in kAccentPresets) {
    if (preset.id == id) return preset;
  }
  return kAccentPresets.first;
}

class CalcSettings {
  const CalcSettings({
    this.themeId = 'liquid_glass',
    this.accentId = 'amber',
    this.buttonShape = ButtonShapeStyle.circle,
    this.numberFormat = NumberFormatStyle.br,
    this.glassIntensity = 0.72,
    this.animatedBackground = true,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
    this.livePreviewEnabled = true,
    this.scientificMode = false,
    this.useRadians = false,
    this.decimalPlaces = -1, // -1 = auto
  });

  final String themeId;
  final String accentId;
  final ButtonShapeStyle buttonShape;
  final NumberFormatStyle numberFormat;
  final double glassIntensity; // 0.2 .. 1.0
  final bool animatedBackground;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final bool livePreviewEnabled;
  final bool scientificMode;
  final bool useRadians;
  final int decimalPlaces; // -1 = automático, 0, 2, 4, 6

  CalcThemeSpec get theme => findThemeById(themeId);
  AccentPreset get accent => findAccentById(accentId);

  CalcSettings copyWith({
    String? themeId,
    String? accentId,
    ButtonShapeStyle? buttonShape,
    NumberFormatStyle? numberFormat,
    double? glassIntensity,
    bool? animatedBackground,
    bool? hapticsEnabled,
    bool? soundEnabled,
    bool? livePreviewEnabled,
    bool? scientificMode,
    bool? useRadians,
    int? decimalPlaces,
  }) {
    return CalcSettings(
      themeId: themeId ?? this.themeId,
      accentId: accentId ?? this.accentId,
      buttonShape: buttonShape ?? this.buttonShape,
      numberFormat: numberFormat ?? this.numberFormat,
      glassIntensity: glassIntensity ?? this.glassIntensity,
      animatedBackground: animatedBackground ?? this.animatedBackground,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      livePreviewEnabled: livePreviewEnabled ?? this.livePreviewEnabled,
      scientificMode: scientificMode ?? this.scientificMode,
      useRadians: useRadians ?? this.useRadians,
      decimalPlaces: decimalPlaces ?? this.decimalPlaces,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeId': themeId,
        'accentId': accentId,
        'buttonShape': buttonShape.name,
        'numberFormat': numberFormat.name,
        'glassIntensity': glassIntensity,
        'animatedBackground': animatedBackground,
        'hapticsEnabled': hapticsEnabled,
        'soundEnabled': soundEnabled,
        'livePreviewEnabled': livePreviewEnabled,
        'scientificMode': scientificMode,
        'useRadians': useRadians,
        'decimalPlaces': decimalPlaces,
      };

  factory CalcSettings.fromJson(Map<String, dynamic> json) {
    final shapeStr = json['buttonShape'] as String? ?? 'circle';
    final formatStr = json['numberFormat'] as String? ?? 'br';
    return CalcSettings(
      themeId: json['themeId'] as String? ?? 'liquid_glass',
      accentId: json['accentId'] as String? ?? 'amber',
      buttonShape: ButtonShapeStyle.values.firstWhere(
        (e) => e.name == shapeStr,
        orElse: () => ButtonShapeStyle.circle,
      ),
      numberFormat: NumberFormatStyle.values.firstWhere(
        (e) => e.name == formatStr,
        orElse: () => NumberFormatStyle.br,
      ),
      glassIntensity:
          ((json['glassIntensity'] as num?)?.toDouble() ?? 0.72).clamp(0.15, 1.0),
      animatedBackground: json['animatedBackground'] as bool? ?? true,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      soundEnabled: json['soundEnabled'] as bool? ?? false,
      livePreviewEnabled: json['livePreviewEnabled'] as bool? ?? true,
      scientificMode: json['scientificMode'] as bool? ?? false,
      useRadians: json['useRadians'] as bool? ?? false,
      decimalPlaces: (json['decimalPlaces'] as num?)?.toInt() ?? -1,
    );
  }
}
