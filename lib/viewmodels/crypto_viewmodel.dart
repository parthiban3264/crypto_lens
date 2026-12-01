import 'package:flutter/material.dart';

import '../data/models/crypto_coin_model.dart';
import '../data/repositories/crypto_repository.dart';

class CryptoViewModel extends ChangeNotifier {
  final CryptoRepository _repository = CryptoRepository();

  List<CryptoCoinModel> coins = [];
  List<CryptoCoinModel> searchResults = [];

  bool isLoading = false;
  bool isSearching = false;

  String? errorMessage;

  String selectedCurrency = 'usd';

  Future<void> fetchMarkets() async {
    isLoading = true;
    errorMessage = null;

    notifyListeners();

    try {
      coins = await _repository.getMarkets(
        currency: selectedCurrency,
        page: 1,
        limit: 20,
      );
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchCoins(String query) async {
    if (query.trim().isEmpty) {
      searchResults = [];
      isSearching = false;
      notifyListeners();
      return;
    }

    isSearching = true;
    notifyListeners();

    try {
      searchResults = await _repository.searchCoins(query);
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    searchResults = [];
    isSearching = false;
    notifyListeners();
  }
}
