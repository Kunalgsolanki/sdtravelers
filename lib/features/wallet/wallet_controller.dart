import 'dart:convert';
import 'dart:math';

import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import 'wallet_model.dart';

/// GetX controller managing SD Travelers demo wallet transactions & balance.
class WalletController extends GetxController {
  WalletController({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  static const _storageKey = 'sd_wallet_transactions_v1';
  final LocalStorageService _storage;

  final RxList<WalletTransaction> transactions = <WalletTransaction>[].obs;
  final RxBool loaded = false.obs;

  int get balance => transactions.fold(2450, (sum, item) {
    return item.kind == WalletTransactionKind.debit
        ? sum - item.amount
        : sum + item.amount;
  });

  int get cashbackEarned => transactions
      .where((item) => item.kind == WalletTransactionKind.cashback)
      .fold(0, (sum, item) => sum + item.amount);

  int get totalSpent => transactions
      .where((item) => item.kind == WalletTransactionKind.debit)
      .fold(0, (sum, item) => sum + item.amount);

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      final raw = await _storage.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          transactions.assignAll(
            decoded.whereType<Map<String, dynamic>>().map(
              WalletTransaction.fromJson,
            ),
          );
        }
      }
    } finally {
      loaded.value = true;
    }
  }

  Future<void> addMockFunds(int amount) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    transactions.insert(
      0,
      WalletTransaction(
        id: 'W${Random.secure().nextInt(900000) + 100000}',
        title: 'Demo wallet top-up',
        amount: amount,
        kind: WalletTransactionKind.credit,
        date: DateTime.now(),
      ),
    );
    await _save();
  }

  Future<void> _save() async {
    final saved = await _storage.saveString(
      _storageKey,
      jsonEncode(transactions.map((item) => item.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save wallet activity.');
  }
}

/// Route-level GetX binding for the Wallet feature.
class WalletBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<WalletController>()) {
      Get.lazyPut<WalletController>(() => WalletController(), fenix: true);
    }
  }
}
