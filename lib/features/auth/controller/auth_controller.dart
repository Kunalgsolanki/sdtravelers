import 'package:get/get.dart';

import '../../../core/services/storage_service.dart';
import '../models/user_model.dart';
import '../repository/auth_repository.dart';

/// GetX controller managing OTP generation, login, registration, and session state.
class AuthController extends GetxController {
  AuthController({AuthRepository? repository, AuthUser? initialUser})
    : _repository = repository ?? LocalAuthRepository() {
    if (initialUser != null) {
      currentUser.value = initialUser;
    }
  }

  final AuthRepository _repository;

  final Rxn<AuthUser> currentUser = Rxn<AuthUser>();
  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();

  String generateRandomOtp() => _repository.generateRandomOtp();

  Future<void> loadCurrentUser() async {
    isLoading.value = true;
    error.value = null;
    try {
      currentUser.value = await _repository.getCurrentUser();
    } on Object catch (err) {
      error.value = err.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<AuthUser?> loginExistingUser(String phone) async {
    AuthUser? user;
    await _run(() async {
      user = await _repository.loginExistingUser(phone);
      currentUser.value = user;
    });
    return user;
  }

  Future<AuthUser> registerAndLogin(AuthUser user) async {
    late AuthUser saved;
    await _run(() async {
      saved = await _repository.registerAndLogin(user);
      currentUser.value = saved;
    });
    return saved;
  }

  Future<AuthUser?> findRegisteredUserByEmail(String email) =>
      _repository.findRegisteredUserByEmail(email);

  Future<void> signOut() async {
    await _run(() async {
      await _repository.signOut();
      currentUser.value = null;
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    isLoading.value = true;
    error.value = null;
    try {
      await action();
    } on Object catch (err) {
      error.value = err.toString();
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }
}

/// Route-level GetX binding for the Authentication feature.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthRepository>()) {
      final storage = Get.isRegistered<GetStorageService>()
          ? Get.find<GetStorageService>()
          : GetStorageService();
      Get.lazyPut<AuthRepository>(
        () => LocalAuthRepository(storage: storage),
        fenix: true,
      );
    }
    if (!Get.isRegistered<AuthController>()) {
      Get.lazyPut<AuthController>(
        () => AuthController(repository: Get.find<AuthRepository>()),
        fenix: true,
      );
    }
  }
}
