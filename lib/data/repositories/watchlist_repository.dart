import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/watchlist_coin_model.dart';

class WatchlistRepository {
  final ApiClient _apiClient;

  WatchlistRepository(this._apiClient);

  Future<bool> checkWatchlist(String coinId) async {
    try {
      final response = await _apiClient.dio.get('/watchlist/$coinId/check');

      return response.data['isWatchlisted'] == true;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Failed to check watchlist',
      );
    }
  }

  Future<void> addToWatchlist({
    required String coinId,
    required String coinName,
    required String coinSymbol,
    required String coinImage,
  }) async {
    try {
      await _apiClient.dio.post(
        '/watchlist',
        data: {
          'coinId': coinId,
          'coinName': coinName,
          'coinSymbol': coinSymbol,
          'coinImage': coinImage,
        },
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Failed to add watchlist',
      );
    }
  }

  Future<void> removeFromWatchlist(String coinId) async {
    try {
      await _apiClient.dio.delete('/watchlist/$coinId');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Failed to remove watchlist',
      );
    }
  }

  // Future<List<dynamic>> getWatchlist() async {
  //   try {
  //     final response = await _apiClient.dio.get('/watchlist');
  //
  //     return response.data is List ? response.data : [];
  //   } on DioException catch (e) {
  //     throw Exception(
  //       e.response?.data?['message'] ?? 'Failed to load watchlist',
  //     );
  //   }
  // }

  Future<List<WatchlistCoinModel>> getWatchlist() async {
    try {
      final response = await _apiClient.dio.get('/watchlist');

      final data = response.data;

      final List<dynamic> items = data is List
          ? data
          : data is Map && data['data'] is List
          ? data['data']
          : [];

      return items
          .map(
            (item) =>
                WatchlistCoinModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Failed to load watchlist',
      );
    }
  }
}
