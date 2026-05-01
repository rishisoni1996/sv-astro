class TarotCard {
  final String id;
  final String numeral;
  final String name;
  final List<String> keywords;
  final String whatShows;
  final String appliesToToday;
  final String questionToCarry;
  final String deckName;

  const TarotCard({
    required this.id,
    required this.numeral,
    required this.name,
    required this.keywords,
    required this.whatShows,
    required this.appliesToToday,
    required this.questionToCarry,
    required this.deckName,
  });

  factory TarotCard.fromJson(Map<String, dynamic> json) {
    return TarotCard(
      id: json['id'] as String? ?? '',
      numeral: json['numeral'] as String? ?? '',
      name: json['name'] as String? ?? '',
      keywords:
          (json['keywords'] as List?)?.map((e) => e.toString()).toList() ??
              const [],
      whatShows: json['whatShows'] as String? ?? '',
      appliesToToday: json['appliesToToday'] as String? ?? '',
      questionToCarry: json['questionToCarry'] as String? ?? '',
      deckName: json['deckName'] as String? ?? '',
    );
  }
}
