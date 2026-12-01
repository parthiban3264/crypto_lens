import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../models/crypto_coin_model.dart';

class CryptoRepository {
  final ApiClient _apiClient = ApiClient();

  Future<List<CryptoCoinModel>> getMarkets({
    String currency = 'usd',
    int page = 1,
    int limit = 20,
    String order = 'market_cap_desc',
  }) async {
    final response = await _apiClient.dio.get(
      ApiConstants.markets,
      queryParameters: {
        'currency': currency,
        'page': page,
        'limit': limit,
        'order': order,
      },
    );

    final List data = response.data;

    return data.map((coin) => CryptoCoinModel.fromJson(coin)).toList();
  }

  Future<List<CryptoCoinModel>> searchCoins(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final response = await _apiClient.dio.get(
      ApiConstants.search,
      queryParameters: {'query': query.trim()},
    );

    final List data = response.data;

    return data.map((coin) => CryptoCoinModel.fromJson(coin)).toList();
  }
}
