import 'package:flutter_app/modules/readings/models/tarot_card.dart';

class Reading {
  final String id;
  final TarotCard card;
  final String pulledAt;
  final bool saved;

  const Reading({
    required this.id,
    required this.card,
    required this.pulledAt,
    required this.saved,
  });

  Reading copyWith({bool? saved}) => Reading(
        id: id,
        card: card,
        pulledAt: pulledAt,
        saved: saved ?? this.saved,
      );

  factory Reading.fromJson(Map<String, dynamic> json) {
    final cardJson = json['card'];
    return Reading(
      id: json['id'] as String? ?? '',
      card: cardJson is Map<String, dynamic>
          ? TarotCard.fromJson(cardJson)
          : const TarotCard(
              id: '',
              numeral: '',
              name: '',
              keywords: [],
              whatShows: '',
              appliesToToday: '',
              questionToCarry: '',
              deckName: '',
            ),
      pulledAt: json['pulledAt'] as String? ?? '',
      saved: json['saved'] as bool? ?? false,
    );
  }
}
