class BirthChart {
  /// Per backend, individual signs may be null after Option-A auto-upsert
  /// if a downstream computation step fails (e.g. geocoding fails → rising
  /// sign null but sun/moon present). UI must handle each sign independently.
  final String? sunSign;
  final String? moonSign;
  final String? risingSign;
  final String birthDate;
  final String? birthTime;
  final String? birthLocation;

  const BirthChart({
    required this.sunSign,
    required this.moonSign,
    required this.risingSign,
    required this.birthDate,
    this.birthTime,
    this.birthLocation,
  });

  factory BirthChart.fromJson(Map<String, dynamic> json) {
    return BirthChart(
      sunSign: json['sunSign'] as String?,
      moonSign: json['moonSign'] as String?,
      risingSign: json['risingSign'] as String?,
      birthDate: json['birthDate'] as String? ?? '',
      birthTime: json['birthTime'] as String?,
      birthLocation: json['birthLocation'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        if (sunSign != null) 'sunSign': sunSign,
        if (moonSign != null) 'moonSign': moonSign,
        if (risingSign != null) 'risingSign': risingSign,
        'birthDate': birthDate,
        if (birthTime != null) 'birthTime': birthTime,
        if (birthLocation != null) 'birthLocation': birthLocation,
      };
}
