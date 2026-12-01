import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/coin_chart_model.dart';
import '../models/coin_detail_model.dart';

class CoinDetailRepository {
  final ApiClient _apiClient;

  CoinDetailRepository(this._apiClient);

  // Get Coin Details
  Future<CoinDetailModel> getCoinDetails({
    required String coinId,
    String currency = 'usd',
  }) async {
    try {
      final response = await _apiClient.dio.get(
        '/crypto/coins/$coinId',
        queryParameters: {'currency': currency},
      );

      return CoinDetailModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Failed to load coin details',
      );
    }
  }

  // Get Coin Chart
  Future<CoinChartModel> getCoinChart({
    required String coinId,
    String currency = 'usd',
    String days = '7',
  }) async {
    try {
      final response = await _apiClient.dio.get(
        '/crypto/coins/$coinId/chart',
        queryParameters: {'currency': currency, 'days': days},
      );

      return CoinChartModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Failed to load price chart',
      );
    }
  }
}
