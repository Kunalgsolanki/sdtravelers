import 'dart:convert';
import 'dart:math';

import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import 'gift_cards_model.dart';

/// GetX controller managing SD Travelers demo gift cards stored in GetStorage.
class GiftCardsController extends GetxController {
  GiftCardsController({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  static const _storageKey = 'sd_gift_cards_v1';
  final LocalStorageService _storage;

  final RxList<TravelGiftCard> cards = <TravelGiftCard>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final raw = await _storage.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final value = jsonDecode(raw);
      if (value is List) {
        cards.assignAll(
          value.whereType<Map<String, dynamic>>().map(TravelGiftCard.fromJson),
        );
      }
    }
  }

  Future<TravelGiftCard> create({
    required int amount,
    required String recipient,
    required String email,
    required String message,
    required String design,
    DateTime? deliveryDate,
  }) async {
    if (amount < 500 || amount > 50000) {
      throw ArgumentError.value(amount, 'amount');
    }
    final code = 'SDG-${Random.secure().nextInt(900000) + 100000}';
    final card = TravelGiftCard(
      code: code,
      amount: amount,
      balance: amount,
      recipient: recipient,
      email: email,
      message: message,
      design: design,
      deliveryDate: deliveryDate,
      createdAt: DateTime.now(),
    );
    cards.insert(0, card);
    await _persist();
    return card;
  }

  Future<void> redeem(String code, int amount) async {
    final index = cards.indexWhere((card) => card.code == code);
    if (index < 0) throw StateError('Gift card code not found.');
    final card = cards[index];
    if (amount <= 0 || amount > card.balance) {
      throw StateError(
        'Enter an amount within the available gift card balance.',
      );
    }
    cards[index] = card.copyWith(balance: card.balance - amount);
    await _persist();
  }

  Future<void> _persist() async {
    final saved = await _storage.saveString(
      _storageKey,
      jsonEncode(cards.map((card) => card.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save gift cards.');
  }
}

/// Route-level GetX binding for the Gift Cards screens.
class GiftCardsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<GiftCardsController>()) {
      Get.lazyPut<GiftCardsController>(
        () => GiftCardsController(),
        fenix: true,
      );
    }
  }
}
