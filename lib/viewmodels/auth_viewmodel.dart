import 'package:flutter/material.dart';

import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  bool isCheckingAuth = true;
  final AuthRepository _repository = AuthRepository();

  bool isLoading = false;
  bool otpSent = false;

  String? errorMessage;
  String? successMessage;

  UserModel? user;

  Future<void> sendOtp(String email) async {
    isLoading = true;
    errorMessage = null;
    successMessage = null;

    notifyListeners();

    try {
      successMessage = await _repository.sendOtp(email);
      otpSent = true;
    } catch (error) {
      errorMessage = _repository.getErrorMessage(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp({required String email, required String otp}) async {
    isLoading = true;
    errorMessage = null;

    notifyListeners();

    try {
      user = await _repository.verifyOtp(email: email, otp: otp);

      return true;
    } catch (error) {
      errorMessage = _repository.getErrorMessage(error);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();

    user = null;
    otpSent = false;
    errorMessage = null;

    notifyListeners();
  }

  // Future<bool> checkAuthStatus() async {
  //   isCheckingAuth = true;
  //   notifyListeners();
  //
  //   try {
  //     final isLoggedIn = await _repository.isLoggedIn();
  //
  //     if (!isLoggedIn) {
  //       return false;
  //     }
  //
  //     user = await _repository.getProfile();
  //
  //     return true;
  //   } catch (error) {
  //     await _repository.logout();
  //     user = null;
  //     return false;
  //   } finally {
  //     isCheckingAuth = false;
  //     notifyListeners();
  //   }
  // }

  Future<bool> checkAuthStatus() async {
    try {
      isCheckingAuth = true;

      final isLoggedIn = await _repository.isLoggedIn();

      if (!isLoggedIn) {
        return false;
      }

      user = await _repository.getProfile();

      return true;
    } catch (error) {
      debugPrint('Auth Check Error: $error');

      await _repository.logout();
      user = null;

      return false;
    } finally {
      isCheckingAuth = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle() async {
    isLoading = true;
    errorMessage = null;

    notifyListeners();

    try {
      user = await _repository.googleLogin();
      return true;
    } catch (error) {
      errorMessage = _repository.getErrorMessage(error);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
