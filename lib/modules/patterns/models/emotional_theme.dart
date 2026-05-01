import 'dart:ui';

class EmotionalTheme {
  final String label;
  final double percent;
  final String colorHex;

  const EmotionalTheme({
    required this.label,
    required this.percent,
    required this.colorHex,
  });

  factory EmotionalTheme.fromJson(Map<String, dynamic> json) {
    return EmotionalTheme(
      label: json['label'] as String? ?? '',
      percent: (json['percent'] as num?)?.toDouble() ?? 0.0,
      colorHex: json['colorHex'] as String? ?? '#C9A7FF',
    );
  }

  /// Parse `#RRGGBB` (with or without alpha) into a Flutter [Color].
  Color get color {
    var hex = colorHex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    final value = int.tryParse(hex, radix: 16);
    return Color(value ?? 0xFFC9A7FF);
  }
}
