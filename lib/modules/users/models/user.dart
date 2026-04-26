import 'package:flutter_app/modules/users/models/birth_chart.dart';

class User {
  final String id;
  final String name;
  final String initials;
  final String? email;
  final String role;
  final bool isPremium;
  final int dreamCount;
  final String memberSince;
  final BirthChart? birthChart;

  const User({
    required this.id,
    required this.name,
    required this.initials,
    required this.email,
    required this.role,
    required this.isPremium,
    required this.dreamCount,
    required this.memberSince,
    required this.birthChart,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      initials: json['initials'] as String? ?? '',
      email: json['email'] as String?,
      role: json['role'] as String? ?? 'user',
      isPremium: json['isPremium'] as bool? ?? false,
      dreamCount: json['dreamCount'] as int? ?? 0,
      memberSince: json['memberSince'] as String? ?? '',
      birthChart: json['birthChart'] is Map<String, dynamic>
          ? BirthChart.fromJson(json['birthChart'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'initials': initials,
        'email': email,
        'role': role,
        'isPremium': isPremium,
        'dreamCount': dreamCount,
        'memberSince': memberSince,
        if (birthChart != null) 'birthChart': birthChart!.toJson(),
      };
}
