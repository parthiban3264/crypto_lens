class WatchlistCoinModel {
  final int id;
  final String coinId;
  final String coinName;
  final String coinSymbol;
  final String coinImage;

  WatchlistCoinModel({
    required this.id,
    required this.coinId,
    required this.coinName,
    required this.coinSymbol,
    required this.coinImage,
  });

  factory WatchlistCoinModel.fromJson(Map<String, dynamic> json) {
    return WatchlistCoinModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      coinId: json['coinId'] ?? json['coin_id'] ?? '',
      coinName: json['coinName'] ?? json['coin_name'] ?? '',
      coinSymbol: json['coinSymbol'] ?? json['coin_symbol'] ?? '',
      coinImage: json['coinImage'] ?? json['coin_image'] ?? '',
    );
  }
}
