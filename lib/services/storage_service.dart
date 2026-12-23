import 'dart:convert';

import 'package:flutter/services.dart';

import '../engine/calc_engine.dart';
import '../theme/calc_theme.dart';

class StorageService {
  static const _channel = MethodChannel('com.vidrocalc/storage');
  static const _settingsKey = 'vidrocalc_settings_v1';
  static const _historyKey = 'vidrocalc_history_v1';

  Future<CalcSettings> loadSettings() async {
    try {
      final raw = await _channel.invokeMethod<String>('getString', {
        'key': _settingsKey,
      });
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return CalcSettings.fromJson(decoded);
      }
    } catch (_) {
      // Fallback to defaults if channel unavailable (e.g., widget test)
    }
    return const CalcSettings();
  }

  Future<void> saveSettings(CalcSettings settings) async {
    try {
      await _channel.invokeMethod<void>('setString', {
        'key': _settingsKey,
        'value': jsonEncode(settings.toJson()),
      });
    } catch (_) {}
  }

  Future<List<HistoryEntry>> loadHistory() async {
    try {
      final raw = await _channel.invokeMethod<String>('getString', {
        'key': _historyKey,
      });
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .whereType<Map<String, dynamic>>()
            .map(HistoryEntry.fromJson)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> saveHistory(List<HistoryEntry> entries) async {
    try {
      final limited = entries.take(120).map((e) => e.toJson()).toList();
      await _channel.invokeMethod<void>('setString', {
        'key': _historyKey,
        'value': jsonEncode(limited),
      });
    } catch (_) {}
  }

  Future<void> playTapFeedback({
    required bool haptics,
    required bool sound,
    bool heavy = false,
  }) async {
    if (haptics) {
      if (heavy) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
    if (sound) {
      try {
        SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }
}
