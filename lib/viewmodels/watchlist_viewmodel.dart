import 'package:flutter/material.dart';

import '../data/models/watchlist_coin_model.dart';
import '../data/repositories/watchlist_repository.dart';

class WatchlistViewModel extends ChangeNotifier {
  final WatchlistRepository _repository;

  WatchlistViewModel(this._repository);

  List<WatchlistCoinModel> watchlist = [];

  bool isWatchlisted = false;
  bool isLoading = false;
  bool isListLoading = false;

  String? errorMessage;

  Future<void> loadWatchlist() async {
    isListLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      watchlist = await _repository.getWatchlist();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isListLoading = false;
      notifyListeners();
    }
  }

  Future<void> checkWatchlist(String coinId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      isWatchlisted = await _repository.checkWatchlist(coinId);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleWatchlist({
    required String coinId,
    required String coinName,
    required String coinSymbol,
    required String coinImage,
  }) async {
    if (isLoading) return false;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      if (isWatchlisted) {
        await _repository.removeFromWatchlist(coinId);
        isWatchlisted = false;
      } else {
        await _repository.addToWatchlist(
          coinId: coinId,
          coinName: coinName,
          coinSymbol: coinSymbol,
          coinImage: coinImage,
        );
        isWatchlisted = true;
      }

      // Refresh saved coins after add/remove.
      await loadWatchlist();

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> removeCoin(String coinId) async {
    try {
      await _repository.removeFromWatchlist(coinId);

      watchlist.removeWhere((coin) => coin.coinId == coinId);

      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
