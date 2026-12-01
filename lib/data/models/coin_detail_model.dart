class CoinDetailModel {
  final String id;
  final String name;
  final String symbol;
  final String image;
  final String description;

  final int? marketCapRank;

  final double? currentPrice;
  final double? marketCap;
  final double? totalVolume;

  final double? priceChange24h;
  final double? priceChange7d;
  final double? priceChange30d;

  final double? high24h;
  final double? low24h;

  final double? ath;
  final double? athChangePercentage;

  final double? atl;
  final double? atlChangePercentage;

  final double? circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;

  final String? lastUpdated;

  CoinDetailModel({
    required this.id,
    required this.name,
    required this.symbol,
    required this.image,
    required this.description,
    this.marketCapRank,
    this.currentPrice,
    this.marketCap,
    this.totalVolume,
    this.priceChange24h,
    this.priceChange7d,
    this.priceChange30d,
    this.high24h,
    this.low24h,
    this.ath,
    this.athChangePercentage,
    this.atl,
    this.atlChangePercentage,
    this.circulatingSupply,
    this.totalSupply,
    this.maxSupply,
    this.lastUpdated,
  });

  factory CoinDetailModel.fromJson(Map<String, dynamic> json) {
    double? toDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    int? toInt(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString());
    }

    return CoinDetailModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      symbol: json['symbol'] ?? '',
      image: json['image'] ?? '',
      description: json['description'] ?? '',
      marketCapRank: toInt(json['market_cap_rank']),
      currentPrice: toDouble(json['current_price']),
      marketCap: toDouble(json['market_cap']),
      totalVolume: toDouble(json['total_volume']),
      priceChange24h: toDouble(json['price_change_percentage_24h']),
      priceChange7d: toDouble(json['price_change_percentage_7d']),
      priceChange30d: toDouble(json['price_change_percentage_30d']),
      high24h: toDouble(json['high_24h']),
      low24h: toDouble(json['low_24h']),
      ath: toDouble(json['ath']),
      athChangePercentage: toDouble(json['ath_change_percentage']),
      atl: toDouble(json['atl']),
      atlChangePercentage: toDouble(json['atl_change_percentage']),
      circulatingSupply: toDouble(json['circulating_supply']),
      totalSupply: toDouble(json['total_supply']),
      maxSupply: toDouble(json['max_supply']),
      lastUpdated: json['last_updated']?.toString(),
    );
  }
}
