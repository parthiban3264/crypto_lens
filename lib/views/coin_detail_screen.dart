import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../viewmodels/coin_detail_viewmodel.dart';
import '../viewmodels/watchlist_viewmodel.dart';

class CoinDetailScreen extends StatefulWidget {
  final String coinId;
  final CoinDetailViewModel viewModel;
  final WatchlistViewModel watchlistViewModel;

  const CoinDetailScreen({
    super.key,
    required this.coinId,
    required this.viewModel,
    required this.watchlistViewModel,
  });

  @override
  State<CoinDetailScreen> createState() => _CoinDetailScreenState();
}

class _CoinDetailScreenState extends State<CoinDetailScreen> {
  static const Color background = Color(0xFF101114);
  static const Color cardColor = Color(0xFF1B1D22);
  static const Color accent = Color(0xFFFFA726);
  static const Color secondaryText = Color(0xFF92959F);

  bool _showFullDescription = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.viewModel.loadCoinScreen(coinId: widget.coinId);
      widget.watchlistViewModel.checkWatchlist(widget.coinId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<CoinDetailViewModel>.value(
          value: widget.viewModel,
        ),
        ChangeNotifierProvider<WatchlistViewModel>.value(
          value: widget.watchlistViewModel,
        ),
      ],
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Column(
            children: [
              // Fixed Header - Does not scroll
              Consumer<CoinDetailViewModel>(
                builder: (context, vm, child) {
                  return _buildFixedHeader(vm.coinDetails);
                },
              ),

              // Scrollable Content
              Expanded(
                child: Consumer<CoinDetailViewModel>(
                  builder: (context, vm, child) {
                    if (vm.isDetailsLoading && vm.coinDetails == null) {
                      return const Center(
                        child: CircularProgressIndicator(color: accent),
                      );
                    }

                    if (vm.detailsError != null && vm.coinDetails == null) {
                      return _errorView(vm.detailsError!);
                    }

                    final coin = vm.coinDetails;

                    if (coin == null) {
                      return const Center(
                        child: Text(
                          'Coin details unavailable',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: accent,
                      backgroundColor: cardColor,
                      onRefresh: () {
                        return vm.loadCoinScreen(coinId: widget.coinId);
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
                        children: [
                          _priceSection(coin),

                          const SizedBox(height: 25),

                          Consumer<WatchlistViewModel>(
                            builder: (context, watchlistVM, child) {
                              return _buildWatchlistButton(watchlistVM, coin);
                            },
                          ),

                          const SizedBox(height: 28),

                          _chartSection(vm),

                          const SizedBox(height: 30),

                          _marketStatistics(coin),

                          const SizedBox(height: 30),

                          _supplySection(coin),

                          const SizedBox(height: 30),

                          _aboutSection(coin),

                          const SizedBox(height: 20),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FIXED HEADER
  // --------------------------------------------------

  Widget _buildFixedHeader(dynamic coin) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 18, 14),
      decoration: BoxDecoration(
        color: background,
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 19,
            ),
          ),

          const SizedBox(width: 5),

          if (coin != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: Image.network(
                coin.image ?? '',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) {
                  return const Icon(
                    Icons.currency_bitcoin_rounded,
                    color: accent,
                    size: 38,
                  );
                },
              ),
            )
          else
            const CircleAvatar(
              radius: 20,
              backgroundColor: cardColor,
              child: Icon(Icons.currency_bitcoin_rounded, color: accent),
            ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coin?.name ?? 'Coin Details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  coin?.symbol.toString().toUpperCase() ?? 'Loading...',
                  style: const TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),

          if (coin != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accent.withValues(alpha: 0.20)),
              ),
              child: Text(
                '#${coin.marketCapRank ?? '-'}',
                style: const TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // PRICE SECTION
  // --------------------------------------------------

  Widget _priceSection(dynamic coin) {
    final double change = (coin.priceChange24h ?? 0).toDouble();
    final bool isPositive = change >= 0;

    final changeColor = isPositive
        ? const Color(0xFF00C087)
        : const Color(0xFFFF5B65);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CURRENT PRICE',
          style: TextStyle(
            color: secondaryText,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),

        const SizedBox(height: 10),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            _currency(coin.currentPrice),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: changeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                children: [
                  Icon(
                    isPositive
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    color: changeColor,
                    size: 17,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${isPositive ? '+' : ''}${change.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: changeColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 9),

            const Text(
              'Past 24 hours',
              style: TextStyle(color: secondaryText, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  // --------------------------------------------------
  // WATCHLIST BUTTON
  // --------------------------------------------------

  Widget _buildWatchlistButton(WatchlistViewModel watchlistVM, dynamic coin) {
    final saved = watchlistVM.isWatchlisted;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        color: saved ? accent.withValues(alpha: 0.12) : cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: saved
              ? accent.withValues(alpha: 0.65)
              : Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: OutlinedButton(
        onPressed: watchlistVM.isLoading
            ? null
            : () async {
                final success = await watchlistVM.toggleWatchlist(
                  coinId: coin.id,
                  coinName: coin.name,
                  coinSymbol: coin.symbol,
                  coinImage: coin.image,
                );

                if (!mounted) return;

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              success
                                  ? (saved
                                        ? Icons.bookmark_remove_rounded
                                        : Icons.bookmark_added_rounded)
                                  : Icons.error_outline_rounded,
                              color: Colors.white,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  success
                                      ? 'Watchlist Updated'
                                      : 'Something went wrong',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  success
                                      ? (saved
                                            ? 'Coin removed from your watchlist'
                                            : 'Coin added to your watchlist')
                                      : (watchlistVM.errorMessage ??
                                            'Please try again later'),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: success
                          ? const Color(0xFF168653)
                          : const Color(0xFFD94343),
                      behavior: SnackBarBehavior.floating,
                      elevation: 8,
                      duration: const Duration(seconds: 3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  );
              },
        style: OutlinedButton.styleFrom(
          foregroundColor: saved ? accent : Colors.white,
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: watchlistVM.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: accent, strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_add_outlined,
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    saved ? 'Added to Watchlist' : 'Add to Watchlist',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // --------------------------------------------------
  // CHART SECTION
  // --------------------------------------------------

  Widget _chartSection(CoinDetailViewModel vm) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF22242B), Color(0xFF191B20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price Chart',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Track market performance',
                      style: TextStyle(color: secondaryText, fontSize: 11),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.show_chart_rounded,
                  color: accent,
                  size: 20,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Time filters
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: vm.chartPeriods.map((period) {
              final selected = vm.selectedPeriod == period['days'];

              return GestureDetector(
                onTap: () {
                  vm.changeChartPeriod(
                    coinId: widget.coinId,
                    days: period['days']!,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    period['label']!,
                    style: TextStyle(
                      color: selected ? Colors.black : secondaryText,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          SizedBox(height: 235, child: _buildChart(vm)),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'Price movement',
                style: TextStyle(color: secondaryText, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // IMPROVED LINE CHART
  // --------------------------------------------------

  Widget _buildChart(CoinDetailViewModel vm) {
    final prices = vm.chartData?.prices ?? [];

    if (vm.isChartLoading && prices.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: accent, strokeWidth: 2),
      );
    }

    if (vm.chartError != null && prices.isEmpty) {
      return Center(
        child: Text(
          vm.chartError!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.redAccent, fontSize: 12),
        ),
      );
    }

    if (prices.isEmpty) {
      return const Center(
        child: Text(
          'No chart data available',
          style: TextStyle(color: secondaryText),
        ),
      );
    }

    final spots = prices.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.price);
    }).toList();

    final values = spots.map((e) => e.y);

    final minPrice = values.reduce((a, b) => a < b ? a : b);

    final maxPrice = values.reduce((a, b) => a > b ? a : b);

    final difference = maxPrice - minPrice;

    final padding = difference == 0 ? maxPrice.abs() * 0.01 : difference * 0.12;

    final safePadding = padding == 0 ? 1.0 : padding;

    final maxX = spots.length > 1 ? (spots.length - 1).toDouble() : 1.0;

    return Stack(
      children: [
        LineChart(
          LineChartData(
            minX: 0,
            maxX: maxX,
            minY: minPrice - safePadding,
            maxY: maxPrice + safePadding,

            // Grid
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: (maxPrice - minPrice) > 0
                  ? (maxPrice - minPrice) / 4
                  : null,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: Colors.white.withValues(alpha: 0.07),
                  strokeWidth: 1,
                  dashArray: [4, 5],
                );
              },
            ),

            // Axis labels
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: spots.length > 1 ? (spots.length - 1) / 3 : 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.round();

                    if (index < 0 || index >= prices.length) {
                      return const SizedBox.shrink();
                    }

                    final date = prices[index].time;

                    final format = vm.selectedPeriod == '1'
                        ? DateFormat('HH:mm')
                        : DateFormat('dd MMM');

                    return Padding(
                      padding: const EdgeInsets.only(top: 9),
                      child: Text(
                        format.format(date.toLocal()),
                        style: const TextStyle(
                          color: secondaryText,
                          fontSize: 9,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            borderData: FlBorderData(show: false),

            // Touch interaction
            lineTouchData: LineTouchData(
              enabled: true,
              touchTooltipData: LineTouchTooltipData(
                tooltipBorderRadius: BorderRadius.all(Radius.circular(10)),
                tooltipPadding: const EdgeInsets.all(10),
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    return LineTooltipItem(
                      _currency(spot.y),
                      const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }).toList();
                },
              ),
              getTouchedSpotIndicator: (barData, spotIndexes) {
                return spotIndexes.map((index) {
                  return TouchedSpotIndicatorData(
                    FlLine(
                      color: accent.withValues(alpha: 0.5),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                    FlDotData(
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 5,
                          color: accent,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                  );
                }).toList();
              },
            ),

            // Line
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.25,
                color: accent,
                barWidth: 2.5,
                isStrokeCapRound: true,

                dotData: const FlDotData(show: false),

                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      accent.withValues(alpha: 0.28),
                      accent.withValues(alpha: 0.02),
                    ],
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(milliseconds: 350),
        ),

        if (vm.isChartLoading)
          const Align(
            alignment: Alignment.topRight,
            child: SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: accent),
            ),
          ),
      ],
    );
  }

  // --------------------------------------------------
  // MARKET STATISTICS
  // --------------------------------------------------

  Widget _marketStatistics(dynamic coin) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Market Statistics', 'Market performance details'),

        const SizedBox(height: 16),

        _statCard(
          'Market Cap',
          _compact(coin.marketCap),
          Icons.pie_chart_outline_rounded,
        ),

        _statCard(
          '24h Trading Volume',
          _compact(coin.totalVolume),
          Icons.bar_chart_rounded,
        ),

        _statCard(
          '24h High',
          _currency(coin.high24h),
          Icons.trending_up_rounded,
        ),

        _statCard(
          '24h Low',
          _currency(coin.low24h),
          Icons.trending_down_rounded,
        ),
      ],
    );
  }

  // --------------------------------------------------
  // SUPPLY INFORMATION
  // --------------------------------------------------

  Widget _supplySection(dynamic coin) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Supply Information', 'Coin circulation and supply'),

        const SizedBox(height: 16),

        _statCard(
          'Circulating Supply',
          _compact(coin.circulatingSupply),
          Icons.currency_exchange_rounded,
        ),

        _statCard(
          'Total Supply',
          _compact(coin.totalSupply),
          Icons.layers_outlined,
        ),

        _statCard(
          'Max Supply',
          _compact(coin.maxSupply),
          Icons.all_inclusive_rounded,
        ),

        _statCard(
          'All-Time High',
          _currency(coin.ath),
          Icons.arrow_upward_rounded,
        ),

        _statCard(
          'All-Time Low',
          _currency(coin.atl),
          Icons.arrow_downward_rounded,
        ),
      ],
    );
  }

  // --------------------------------------------------
  // REUSABLE STAT CARD
  // --------------------------------------------------

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.045)),
      ),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: accent, size: 19),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: secondaryText, fontSize: 12),
            ),
          ),

          const SizedBox(width: 8),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // ABOUT SECTION - VIEW MORE / VIEW LESS
  // --------------------------------------------------

  Widget _aboutSection(dynamic coin) {
    final description = _stripHtml(coin.description?.toString() ?? '');

    if (description.isEmpty) {
      return const SizedBox.shrink();
    }

    const int previewLength = 260;

    final bool canExpand = description.length > previewLength;

    final String displayedText = !_showFullDescription && canExpand
        ? '${description.substring(0, previewLength)}...'
        : description;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: accent, size: 20),
              SizedBox(width: 9),
              Text(
                'About',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: Text(
              displayedText,
              style: const TextStyle(
                color: secondaryText,
                height: 1.7,
                fontSize: 13,
              ),
            ),
          ),

          if (canExpand) ...[
            const SizedBox(height: 13),

            GestureDetector(
              onTap: () {
                setState(() {
                  _showFullDescription = !_showFullDescription;
                });
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _showFullDescription ? 'View Less' : 'View More',
                    style: const TextStyle(
                      color: accent,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 5),

                  Icon(
                    _showFullDescription
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: accent,
                    size: 19,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SECTION TITLE
  // --------------------------------------------------

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          subtitle,
          style: const TextStyle(color: secondaryText, fontSize: 11),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // ERROR VIEW
  // --------------------------------------------------

  Widget _errorView(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 45,
            ),

            const SizedBox(height: 15),

            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),

            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: () {
                widget.viewModel.loadCoinScreen(coinId: widget.coinId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HELPERS
  // --------------------------------------------------

  String _currency(num? value) {
    if (value == null) return '--';

    return NumberFormat.currency(
      locale: 'en_US',
      symbol: '\$',
      decimalDigits: value < 1 ? 6 : 2,
    ).format(value);
  }

  String _compact(num? value) {
    if (value == null) return '--';

    return NumberFormat.compact(locale: 'en_US').format(value);
  }

  String _stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();
  }
}
