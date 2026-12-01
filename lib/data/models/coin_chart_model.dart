class CoinChartPoint {
  final DateTime time;
  final double price;

  CoinChartPoint({required this.time, required this.price});

  factory CoinChartPoint.fromList(List<dynamic> data) {
    return CoinChartPoint(
      time: DateTime.fromMillisecondsSinceEpoch((data[0] as num).toInt()),
      price: (data[1] as num).toDouble(),
    );
  }
}

class CoinChartModel {
  final String coinId;
  final String currency;
  final String days;
  final List<CoinChartPoint> prices;

  CoinChartModel({
    required this.coinId,
    required this.currency,
    required this.days,
    required this.prices,
  });

  factory CoinChartModel.fromJson(Map<String, dynamic> json) {
    final priceData = json['prices'] as List? ?? [];

    return CoinChartModel(
      coinId: json['coin_id'] ?? '',
      currency: json['currency'] ?? 'usd',
      days: json['days']?.toString() ?? '7',
      prices: priceData
          .whereType<List>()
          .where((item) => item.length >= 2)
          .map((item) => CoinChartPoint.fromList(item))
          .toList(),
    );
  }
}
