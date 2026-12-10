class TravelGiftCard {
  const TravelGiftCard({
    required this.code,
    required this.amount,
    required this.balance,
    required this.recipient,
    required this.email,
    required this.message,
    required this.design,
    required this.deliveryDate,
    required this.createdAt,
  });

  final String code;
  final int amount;
  final int balance;
  final String recipient;
  final String email;
  final String message;
  final String design;
  final DateTime? deliveryDate;
  final DateTime createdAt;

  TravelGiftCard copyWith({int? balance}) => TravelGiftCard(
    code: code,
    amount: amount,
    balance: balance ?? this.balance,
    recipient: recipient,
    email: email,
    message: message,
    design: design,
    deliveryDate: deliveryDate,
    createdAt: createdAt,
  );

  Map<String, Object?> toJson() => {
    'code': code,
    'amount': amount,
    'balance': balance,
    'recipient': recipient,
    'email': email,
    'message': message,
    'design': design,
    'deliveryDate': deliveryDate?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory TravelGiftCard.fromJson(Map<String, dynamic> json) => TravelGiftCard(
    code: json['code'] as String? ?? '',
    amount: json['amount'] as int? ?? 0,
    balance: json['balance'] as int? ?? 0,
    recipient: json['recipient'] as String? ?? '',
    email: json['email'] as String? ?? '',
    message: json['message'] as String? ?? '',
    design: json['design'] as String? ?? 'Coastal escape',
    deliveryDate: DateTime.tryParse(json['deliveryDate'] as String? ?? ''),
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}
