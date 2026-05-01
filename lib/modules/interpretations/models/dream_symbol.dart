class DreamSymbol {
  final String id;
  final String emoji;
  final String name;
  final int occurrenceCount;
  final String lastSeenLabel;

  const DreamSymbol({
    required this.id,
    required this.emoji,
    required this.name,
    required this.occurrenceCount,
    required this.lastSeenLabel,
  });

  factory DreamSymbol.fromJson(Map<String, dynamic> json) {
    return DreamSymbol(
      id: json['id'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '',
      name: json['name'] as String? ?? '',
      occurrenceCount: json['occurrenceCount'] as int? ?? 0,
      lastSeenLabel: json['lastSeenLabel'] as String? ?? '',
    );
  }
}
