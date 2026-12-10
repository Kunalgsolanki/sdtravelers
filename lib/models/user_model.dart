class AuthUser {
  const AuthUser({
    required this.phone,
    required this.fullName,
    required this.email,
    this.tier = 'SD SILVER',
    this.memberSince = '2026',
    this.points,
    this.walletBalance,
  });

  static const guest = AuthUser(phone: '', fullName: 'Traveller', email: '');

  final String phone;
  final String fullName;
  final String email;
  final String tier;
  final String memberSince;
  final int? points;
  final int? walletBalance;

  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Traveller';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  AuthUser copyWith({
    String? phone,
    String? fullName,
    String? email,
    String? tier,
    String? memberSince,
    int? points,
    int? walletBalance,
  }) {
    return AuthUser(
      phone: phone ?? this.phone,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      tier: tier ?? this.tier,
      memberSince: memberSince ?? this.memberSince,
      points: points ?? this.points,
      walletBalance: walletBalance ?? this.walletBalance,
    );
  }

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'fullName': fullName,
    'email': email,
    'tier': tier,
    'memberSince': memberSince,
    'points': points,
    'walletBalance': walletBalance,
  };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      phone: (json['phone'] as String?) ?? '',
      fullName: (json['fullName'] as String?) ?? 'Traveller',
      email: (json['email'] as String?) ?? '',
      tier: (json['tier'] as String?) ?? 'SD SILVER',
      memberSince: (json['memberSince'] as String?) ?? '2026',
      points: json['points'] as int?,
      walletBalance: json['walletBalance'] as int?,
    );
  }
}
