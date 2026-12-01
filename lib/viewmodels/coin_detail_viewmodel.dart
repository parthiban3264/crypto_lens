import 'package:flutter/material.dart';

import '../data/models/coin_chart_model.dart';
import '../data/models/coin_detail_model.dart';
import '../data/repositories/coin_detail_repository.dart';

class CoinDetailViewModel extends ChangeNotifier {
  final CoinDetailRepository _repository;

  CoinDetailViewModel(this._repository);

  // Coin Details
  CoinDetailModel? coinDetails;

  bool isDetailsLoading = false;
  String? detailsError;

  // Chart Data
  CoinChartModel? chartData;

  bool isChartLoading = false;
  String? chartError;

  // Selected Period
  String selectedPeriod = '7';

  final List<Map<String, String>> chartPeriods = [
    {'label': '1D', 'days': '1'},
    {'label': '7D', 'days': '7'},
    {'label': '30D', 'days': '30'},
    {'label': '90D', 'days': '90'},
    {'label': '1Y', 'days': '365'},
  ];

  // Load Coin Details
  Future<void> loadCoinDetails({
    required String coinId,
    String currency = 'usd',
  }) async {
    isDetailsLoading = true;
    detailsError = null;
    notifyListeners();

    try {
      coinDetails = await _repository.getCoinDetails(
        coinId: coinId,
        currency: currency,
      );
    } catch (e) {
      detailsError = e.toString();
    } finally {
      isDetailsLoading = false;
      notifyListeners();
    }
  }

  // Load Coin Chart
  Future<void> loadCoinChart({
    required String coinId,
    String currency = 'usd',
    String? days,
  }) async {
    final period = days ?? selectedPeriod;

    isChartLoading = true;
    chartError = null;
    notifyListeners();

    try {
      chartData = await _repository.getCoinChart(
        coinId: coinId,
        currency: currency,
        days: period,
      );

      selectedPeriod = period;
    } catch (e) {
      chartError = e.toString();
    } finally {
      isChartLoading = false;
      notifyListeners();
    }
  }

  // Change Chart Period
  Future<void> changeChartPeriod({
    required String coinId,
    required String days,
    String currency = 'usd',
  }) async {
    if (selectedPeriod == days && chartData != null) return;

    await loadCoinChart(coinId: coinId, currency: currency, days: days);
  }

  // Load Everything
  Future<void> loadCoinScreen({
    required String coinId,
    String currency = 'usd',
  }) async {
    await Future.wait([
      loadCoinDetails(coinId: coinId, currency: currency),
      loadCoinChart(coinId: coinId, currency: currency),
    ]);
  }
}
