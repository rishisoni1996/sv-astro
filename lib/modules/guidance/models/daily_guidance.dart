class DailyGuidance {
  final String date;
  final String dateBadge;
  final String greeting;
  final String headline;
  final String subtext;

  const DailyGuidance({
    required this.date,
    required this.dateBadge,
    required this.greeting,
    required this.headline,
    required this.subtext,
  });

  factory DailyGuidance.fromJson(Map<String, dynamic> json) {
    return DailyGuidance(
      date: json['date'] as String? ?? '',
      dateBadge: json['dateBadge'] as String? ?? '',
      greeting: json['greeting'] as String? ?? '',
      headline: json['headline'] as String? ?? '',
      subtext: json['subtext'] as String? ?? '',
    );
  }
}
