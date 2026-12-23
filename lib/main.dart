import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'engine/calc_engine.dart';
import 'screens/calculator_screen.dart';
import 'services/storage_service.dart';
import 'theme/calc_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final storage = StorageService();
  final settings = await storage.loadSettings();
  final history = await storage.loadHistory();
  runApp(
    VidroCalcApp(
      initialSettings: settings,
      initialHistory: history,
      storage: storage,
    ),
  );
}

class VidroCalcApp extends StatefulWidget {
  const VidroCalcApp({
    super.key,
    required this.initialSettings,
    required this.initialHistory,
    required this.storage,
  });

  final CalcSettings initialSettings;
  final List<HistoryEntry> initialHistory;
  final StorageService storage;

  @override
  State<VidroCalcApp> createState() => _VidroCalcAppState();
}

class _VidroCalcAppState extends State<VidroCalcApp> {
  late CalcSettings _settings = widget.initialSettings;
  late List<HistoryEntry> _history = widget.initialHistory;

  void _updateSettings(CalcSettings next) {
    setState(() => _settings = next);
    widget.storage.saveSettings(next);
  }

  void _updateHistory(List<HistoryEntry> next) {
    setState(() => _history = next);
    widget.storage.saveHistory(next);
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = _settings.theme;
    return MaterialApp(
      title: 'VidroCalc Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: activeTheme.isDark ? Brightness.dark : Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _settings.accent.color,
          brightness: activeTheme.isDark ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: CalculatorScreen(
        settings: _settings,
        history: _history,
        storage: widget.storage,
        onSettingsChanged: _updateSettings,
        onHistoryChanged: _updateHistory,
      ),
    );
  }
}
