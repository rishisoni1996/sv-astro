class Subscription {
  final String planId;
  final String status; // trial | active | cancelled | expired
  final bool isPremium;
  final String? trialEndsAt;
  final String? expiresAt;
  final String planLabel;
  final String renewsLabel;

  const Subscription({
    required this.planId,
    required this.status,
    required this.isPremium,
    required this.trialEndsAt,
    required this.expiresAt,
    required this.planLabel,
    required this.renewsLabel,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      planId: json['planId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      isPremium: json['isPremium'] as bool? ?? false,
      trialEndsAt: json['trialEndsAt'] as String?,
      expiresAt: json['expiresAt'] as String?,
      planLabel: json['planLabel'] as String? ?? '',
      renewsLabel: json['renewsLabel'] as String? ?? '',
    );
  }
}
