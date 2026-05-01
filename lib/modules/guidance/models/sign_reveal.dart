class SignReveal {
  /// "sun" | "moon" | "rising"
  final String position;
  final String signName;
  final String label;
  final String description;

  const SignReveal({
    required this.position,
    required this.signName,
    required this.label,
    required this.description,
  });

  factory SignReveal.fromJson(Map<String, dynamic> json) {
    return SignReveal(
      position: json['position'] as String? ?? '',
      signName: json['signName'] as String? ?? '',
      label: json['label'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}
