import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';

class AuthController extends GetxController {
  AuthController(
      this._loginUseCase, this._getProfileUseCase, this._logoutUseCase);

  final LoginUseCase _loginUseCase;
  final GetProfileUseCase _getProfileUseCase;
  final LogoutUseCase _logoutUseCase;

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final profile = Rxn<AuthUserEntity>();

  void togglePasswordVisibility() {
    obscurePassword.toggle();
  }

  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      Get.snackbar('Validasi', 'Username dan password wajib diisi');
      return;
    }

    isLoading.value = true;
    final loginResult =
        await _loginUseCase(username: username, password: password);
    if (!loginResult.isSuccess) {
      isLoading.value = false;
      Get.snackbar('Login gagal', loginResult.error ?? 'Terjadi kesalahan');
      return;
    }

    final profileResult = await _getProfileUseCase();
    isLoading.value = false;

    if (!profileResult.isSuccess) {
      Get.snackbar('Login gagal', profileResult.error ?? 'Terjadi kesalahan');
      return;
    }

    profile.value = profileResult.data;
    Get.offAllNamed(AppRoutes.productList);
  }

  Future<void> logout() async {
    isLoading.value = true;
    final result = await _logoutUseCase();
    isLoading.value = false;

    if (!result.isSuccess) {
      Get.snackbar('Logout gagal', result.error ?? 'Terjadi kesalahan');
      return;
    }

    profile.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
