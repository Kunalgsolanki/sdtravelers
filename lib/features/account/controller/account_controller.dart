import 'package:get/get.dart';

import '../../auth/controller/auth_controller.dart';
import '../models/account_models.dart';
import '../repository/account_repository.dart';

/// GetX controller managing saved travellers, documents, fare targets,
/// and theme/locale/currency preferences.
class AccountController extends GetxController {
  AccountController({AccountRepository? repository})
    : _repository = repository ?? LocalAccountRepository();

  final AccountRepository _repository;

  final RxList<SavedTraveller> travellers = <SavedTraveller>[].obs;
  final RxList<TravelDocument> documents = <TravelDocument>[].obs;
  final RxList<PriceAlert> priceAlerts = <PriceAlert>[].obs;
  final Rx<AccountPreferences> preferences = const AccountPreferences().obs;
  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      travellers.assignAll(await _repository.loadTravellers());
      documents.assignAll(await _repository.loadDocuments());
      priceAlerts.assignAll(await _repository.loadPriceAlerts());
      preferences.value = await _repository.loadPreferences();
    } on Object catch (err) {
      error.value = err.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveTraveller(SavedTraveller traveller) async {
    final next = [
      for (final existing in travellers)
        if (existing.id != traveller.id) existing,
      traveller,
    ];
    await _repository.saveTravellers(next);
    travellers.assignAll(next);
    error.value = null;
  }

  Future<void> removeTraveller(String id) async {
    final next = travellers.where((item) => item.id != id).toList();
    await _repository.saveTravellers(next);
    travellers.assignAll(next);
    error.value = null;
  }

  Future<void> saveDocument(TravelDocument document) async {
    final next = [
      for (final existing in documents)
        if (existing.id != document.id) existing,
      document,
    ];
    await _repository.saveDocuments(next);
    documents.assignAll(next);
    error.value = null;
  }

  Future<void> removeDocument(String id) async {
    final next = documents.where((item) => item.id != id).toList();
    await _repository.saveDocuments(next);
    documents.assignAll(next);
    error.value = null;
  }

  Future<void> savePriceAlert(PriceAlert alert) async {
    final next = [
      for (final existing in priceAlerts)
        if (existing.id != alert.id) existing,
      alert,
    ];
    await _repository.savePriceAlerts(next);
    priceAlerts.assignAll(next);
    error.value = null;
  }

  Future<void> removePriceAlert(String id) async {
    final next = priceAlerts.where((item) => item.id != id).toList();
    await _repository.savePriceAlerts(next);
    priceAlerts.assignAll(next);
    error.value = null;
  }

  Future<void> savePreferences(AccountPreferences nextPreferences) async {
    final previous = preferences.value;
    preferences.value = nextPreferences;
    error.value = null;
    try {
      await _repository.savePreferences(nextPreferences);
    } on Object {
      preferences.value = previous;
      rethrow;
    }
  }
}

/// Route-level GetX binding for the Account & Preferences screens.
class AccountBinding extends Bindings {
  @override
  void dependencies() {
    AuthBinding().dependencies();
    if (!Get.isRegistered<AccountRepository>()) {
      Get.lazyPut<AccountRepository>(
        () => LocalAccountRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<AccountController>()) {
      Get.lazyPut<AccountController>(
        () => AccountController(repository: Get.find<AccountRepository>()),
        fenix: true,
      );
    }
  }
}
