import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient();
  final TokenStorage _tokenStorage = TokenStorage();

  Future<String> sendOtp(String email) async {
    final response = await _apiClient.dio.post(
      ApiConstants.sendOtp,
      data: {'email': email},
    );

    return response.data['message'] ?? 'OTP sent successfully';
  }

  Future<UserModel> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _apiClient.dio.post(
      ApiConstants.verifyOtp,
      data: {'email': email, 'otp': otp},
    );

    final data = response.data;

    final token = data['access_token'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('Access token not received');
    }

    await _tokenStorage.saveToken(token.toString());

    return UserModel.fromJson(data['user']);
  }

  Future<void> logout() async {
    await _tokenStorage.removeToken();
  }

  Future<bool> isLoggedIn() async {
    return await _tokenStorage.hasToken();
  }

  String getErrorMessage(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map && data['message'] != null) {
        final message = data['message'];

        if (message is List) {
          return message.join(', ');
        }

        return message.toString();
      }

      if (error.response?.statusCode == 401) {
        return 'Invalid OTP';
      }

      if (error.response?.statusCode == 429) {
        return 'Too many requests. Please try again later.';
      }

      if (error.response == null) {
        return 'Unable to connect to server. Check your internet connection.';
      }
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<UserModel> getProfile() async {
    final response = await _apiClient.dio.get(ApiConstants.profile);

    final data = response.data;

    // Supports both { user: {...} } and direct user responses.
    final userData = data['user'] ?? data;

    return UserModel.fromJson(userData);
  }

  Future<UserModel> googleLogin() async {
    try {
      // Step 1: Google Authentication
      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();
      // Step 2: Get ID Token
      final String? idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google ID Token not received');
      }

      debugPrint('Google ID Token received successfully');

      // Step 3: Send token to NestJS backend
      final response = await _apiClient.dio.post(
        ApiConstants.googleLogin,
        data: {'idToken': idToken},
      );
      // Step 4: Validate backend response
      final data = response.data;

      final token = data['access_token'];

      if (token == null || token.toString().isEmpty) {
        throw Exception('Backend access token not received');
      }

      // Step 5: Save JWT
      await _tokenStorage.saveToken(token.toString());

      // Step 6: Return User
      return UserModel.fromJson(data['user']);
    } on GoogleSignInException catch (e) {
      debugPrint('Google Sign-In Error: ${e.code}');
      debugPrint('Description: ${e.description}');

      rethrow;
    } on DioException catch (e) {
      debugPrint('Google Backend API Error: ${e.message}');
      debugPrint('Status Code: ${e.response?.statusCode}');
      debugPrint('Response: ${e.response?.data}');

      rethrow;
    } catch (e) {
      debugPrint('Google Login Exception: $e');
      rethrow;
    }
  }
}
