import 'package:flutter_app/modules/interpretations/models/dream_symbol.dart';

class Interpretation {
  final String id;
  final String dreamId;
  final String status; // pending | processing | done | failed
  final String? coreMeaning;
  final String? whatReveals;
  final String? guidance;
  final List<DreamSymbol> symbols;
  final bool isPremiumLocked;

  const Interpretation({
    required this.id,
    required this.dreamId,
    required this.status,
    required this.coreMeaning,
    required this.whatReveals,
    required this.guidance,
    required this.symbols,
    required this.isPremiumLocked,
  });

  bool get isTerminal => status == 'done' || status == 'failed';
  bool get isReady => status == 'done';

  factory Interpretation.fromJson(Map<String, dynamic> json) {
    return Interpretation(
      id: json['id'] as String? ?? '',
      dreamId: json['dreamId'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      coreMeaning: json['coreMeaning'] as String?,
      whatReveals: json['whatReveals'] as String?,
      guidance: json['guidance'] as String?,
      symbols: (json['symbols'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(DreamSymbol.fromJson)
              .toList() ??
          const [],
      isPremiumLocked: json['isPremiumLocked'] as bool? ?? false,
    );
  }
}
