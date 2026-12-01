import '../../../core/network/api_client.dart';
import '../models/user_model.dart';

class ProfileRepository {
  final ApiClient _apiClient;

  ProfileRepository(this._apiClient);

  Future<UserModel> getProfile() async {
    try {
      final response = await _apiClient.dio.get('/users/profile');

      final responseData = Map<String, dynamic>.from(response.data);

      final userData = Map<String, dynamic>.from(responseData['user']);

      final user = UserModel.fromJson(userData);

      return user;
    } catch (e) {
      throw Exception('Failed to load profile: $e');
    }
  }
}
