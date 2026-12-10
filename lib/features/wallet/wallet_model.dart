enum WalletTransactionKind { credit, debit, refund, cashback }

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.kind,
    required this.date,
  });

  final String id;
  final String title;
  final int amount;
  final WalletTransactionKind kind;
  final DateTime date;

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'kind': kind.name,
    'date': date.toIso8601String(),
  };

  factory WalletTransaction.fromJson(Map<String, dynamic> json) =>
      WalletTransaction(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Wallet activity',
        amount: json['amount'] as int? ?? 0,
        kind: WalletTransactionKind.values.firstWhere(
          (value) => value.name == json['kind'],
          orElse: () => WalletTransactionKind.credit,
        ),
        date:
            DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      );
}
