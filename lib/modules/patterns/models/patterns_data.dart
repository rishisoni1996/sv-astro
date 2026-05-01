import 'package:flutter_app/modules/interpretations/models/dream_symbol.dart';
import 'package:flutter_app/modules/patterns/models/emotional_theme.dart';

class PatternsData {
  final String weekStart;
  final List<DreamSymbol> recurringSymbols;
  final List<EmotionalTheme> themes;
  final String? weeklySummary;
  final bool isSummaryLocked;

  const PatternsData({
    required this.weekStart,
    required this.recurringSymbols,
    required this.themes,
    required this.weeklySummary,
    required this.isSummaryLocked,
  });

  factory PatternsData.fromJson(Map<String, dynamic> json) {
    return PatternsData(
      weekStart: json['weekStart'] as String? ?? '',
      recurringSymbols: (json['recurringSymbols'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(DreamSymbol.fromJson)
              .toList() ??
          const [],
      themes: (json['themes'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(EmotionalTheme.fromJson)
              .toList() ??
          const [],
      weeklySummary: json['weeklySummary'] as String?,
      isSummaryLocked: json['isSummaryLocked'] as bool? ?? false,
    );
  }
}
