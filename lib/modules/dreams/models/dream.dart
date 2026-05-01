/// Allowed values for [Dream.typeTags]. Backend rejects unknown values with 422.
const List<String> kDreamTypeTags = [
  'Nightmare',
  'Recurring',
  'Lucid',
  'Vivid',
  'Fragment',
];

/// Allowed values for [Dream.emotionTags]. Backend rejects unknown values with 422.
const List<String> kDreamEmotionTags = [
  'Peaceful',
  'Anxious',
  'Confused',
  'Inspired',
  'Heavy',
];

class Dream {
  final String id;
  final String? title;
  final String content;
  final List<String> typeTags;
  final List<String> emotionTags;
  final String recordedAt;
  final String dateNumber;
  final String dateDay;
  final String timestamp;
  final bool hasInterpretation;

  const Dream({
    required this.id,
    required this.title,
    required this.content,
    required this.typeTags,
    required this.emotionTags,
    required this.recordedAt,
    required this.dateNumber,
    required this.dateDay,
    required this.timestamp,
    required this.hasInterpretation,
  });

  factory Dream.fromJson(Map<String, dynamic> json) {
    return Dream(
      id: json['id'] as String? ?? '',
      title: json['title'] as String?,
      content: json['content'] as String? ?? '',
      typeTags: (json['typeTags'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      emotionTags: (json['emotionTags'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      recordedAt: json['recordedAt'] as String? ?? '',
      dateNumber: json['dateNumber'] as String? ?? '',
      dateDay: json['dateDay'] as String? ?? '',
      timestamp: json['timestamp'] as String? ?? '',
      hasInterpretation: json['hasInterpretation'] as bool? ?? false,
    );
  }
}

class DreamsPage {
  final List<Dream> data;
  final int total;
  final int page;
  final int limit;

  const DreamsPage({
    required this.data,
    required this.total,
    required this.page,
    required this.limit,
  });

  factory DreamsPage.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(Dream.fromJson)
            .toList() ??
        const <Dream>[];
    return DreamsPage(
      data: list,
      total: json['total'] as int? ?? list.length,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? list.length,
    );
  }
}
