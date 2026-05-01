class SubscriptionPlan {
  final String id; // weekly | monthly | annual
  final String title;
  final String price;
  final String unit;
  final String? badge;

  const SubscriptionPlan({
    required this.id,
    required this.title,
    required this.price,
    required this.unit,
    required this.badge,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      price: json['price'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      badge: json['badge'] as String?,
    );
  }
}
