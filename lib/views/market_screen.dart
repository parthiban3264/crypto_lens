import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/network/api_client.dart';
import '../data/models/crypto_coin_model.dart';
import '../data/repositories/coin_detail_repository.dart';
import '../viewmodels/coin_detail_viewmodel.dart';
import '../viewmodels/crypto_viewmodel.dart';
import '../viewmodels/watchlist_viewmodel.dart';
import 'coin_detail_screen.dart';

enum CoinFilter { all, gainers, losers }

enum CoinSort { marketCap, priceHigh, priceLow, topGainers, topLosers }

class MarketScreen extends StatefulWidget {
  final ValueChanged<CryptoCoinModel>? onCoinTap;

  const MarketScreen({super.key, this.onCoinTap});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final TextEditingController searchController = TextEditingController();

  Timer? _searchDebounce;

  CoinFilter _selectedFilter = CoinFilter.all;
  CoinSort _selectedSort = CoinSort.marketCap;

  static const Color background = Color(0xFF101114);
  static const Color cardColor = Color(0xFF1B1D22);
  static const Color accent = Color(0xFFF7931A);
  static const Color secondaryText = Color(0xFF92959F);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<CryptoViewModel>().fetchMarkets();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // SEARCH WITH DEBOUNCE
  // --------------------------------------------------

  void _onSearchChanged(String value) {
    setState(() {});

    _searchDebounce?.cancel();

    final viewModel = context.read<CryptoViewModel>();

    if (value.trim().isEmpty) {
      viewModel.clearSearch();
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      viewModel.searchCoins(value.trim());
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();

    context.read<CryptoViewModel>().clearSearch();

    setState(() {});
  }

  // --------------------------------------------------
  // FILTER AND SORT
  // --------------------------------------------------

  List<CryptoCoinModel> _getDisplayCoins(CryptoViewModel viewModel) {
    final isSearching = searchController.text.trim().isNotEmpty;

    final source = isSearching ? viewModel.searchResults : viewModel.coins;

    List<CryptoCoinModel> result = List.from(source);

    // Filter
    switch (_selectedFilter) {
      case CoinFilter.all:
        break;

      case CoinFilter.gainers:
        result = result
            .where((coin) => coin.priceChangePercentage24h > 0)
            .toList();
        break;

      case CoinFilter.losers:
        result = result
            .where((coin) => coin.priceChangePercentage24h < 0)
            .toList();
        break;
    }

    // Sort
    switch (_selectedSort) {
      case CoinSort.marketCap:
        result.sort((a, b) => a.marketCapRank.compareTo(b.marketCapRank));
        break;

      case CoinSort.priceHigh:
        result.sort((a, b) => b.currentPrice.compareTo(a.currentPrice));
        break;

      case CoinSort.priceLow:
        result.sort((a, b) => a.currentPrice.compareTo(b.currentPrice));
        break;

      case CoinSort.topGainers:
        result.sort(
          (a, b) =>
              b.priceChangePercentage24h.compareTo(a.priceChangePercentage24h),
        );
        break;

      case CoinSort.topLosers:
        result.sort(
          (a, b) =>
              a.priceChangePercentage24h.compareTo(b.priceChangePercentage24h),
        );
        break;
    }

    return result;
  }

  // --------------------------------------------------
  // REFRESH
  // --------------------------------------------------

  Future<void> _refreshMarkets() async {
    if (context.read<CryptoViewModel>().isLoading) return;

    await context.read<CryptoViewModel>().fetchMarkets();
  }

  // --------------------------------------------------
  // MAIN BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          // Background ambient glow
          Positioned(
            top: -110,
            right: -100,
            child: _blurGlow(size: 260, color: accent.withValues(alpha: 0.13)),
          ),

          Positioned(
            top: 280,
            left: -150,
            child: _blurGlow(
              size: 220,
              color: const Color(0xFF9B5DE5).withValues(alpha: 0.07),
            ),
          ),

          SafeArea(
            child: Consumer<CryptoViewModel>(
              builder: (context, viewModel, child) {
                final isSearching = searchController.text.trim().isNotEmpty;

                final displayCoins = _getDisplayCoins(viewModel);

                return Column(
                  children: [
                    _buildHeader(viewModel),

                    Expanded(
                      child: _buildContent(
                        viewModel,
                        displayCoins,
                        isSearching,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // BLURRED BACKGROUND
  // --------------------------------------------------

  Widget _blurGlow({required double size, required Color color}) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 75, sigmaY: 75),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader(CryptoViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        children: [
          Row(
            children: [
              // App logo
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB74D), Color(0xFFF7931A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.currency_bitcoin_rounded,
                  color: Colors.black,
                  size: 29,
                ),
              ),

              const SizedBox(width: 13),

              // App name
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CryptoLens',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.7,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Your crypto market overview',
                      style: TextStyle(color: secondaryText, fontSize: 11),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 9),

              // Refresh button
              _buildRefreshButton(viewModel),
            ],
          ),

          const SizedBox(height: 23),

          _buildSearchBar(viewModel),

          const SizedBox(height: 17),

          _buildFilterRow(),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // REFRESH BUTTON
  // --------------------------------------------------

  Widget _buildRefreshButton(CryptoViewModel viewModel) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 43,
      width: 43,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: 'Refresh market',
        onPressed: viewModel.isLoading ? null : _refreshMarkets,
        icon: viewModel.isLoading
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(color: accent, strokeWidth: 2),
              )
            : const Icon(Icons.refresh_rounded, color: Colors.white, size: 21),
      ),
    );
  }

  // --------------------------------------------------
  // SEARCH BAR
  // --------------------------------------------------

  Widget _buildSearchBar(CryptoViewModel viewModel) {
    return Container(
      height: 55,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: _onSearchChanged,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search Bitcoin, Ethereum...',
          hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded, color: accent, size: 23),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: _clearSearch,
                  icon: const Icon(Icons.close_rounded, color: secondaryText),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 17),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FILTER ROW
  // --------------------------------------------------

  Widget _buildFilterRow() {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('All Coins', CoinFilter.all),
                const SizedBox(width: 8),
                _filterChip('Gainers', CoinFilter.gainers),
                const SizedBox(width: 8),
                _filterChip('Losers', CoinFilter.losers),
              ],
            ),
          ),
        ),

        const SizedBox(width: 8),

        GestureDetector(
          onTap: _showSortSheet,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: const Row(
              children: [
                Icon(Icons.sort_rounded, color: accent, size: 17),
                SizedBox(width: 5),
                Text(
                  'Sort',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String title, CoinFilter filter) {
    final selected = _selectedFilter == filter;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.15) : cardColor,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? accent : secondaryText,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // SORT BOTTOM SHEET
  // --------------------------------------------------

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, sheetSetState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
              decoration: const BoxDecoration(
                color: Color(0xFF1B1D22),
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 4,
                    width: 38,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Row(
                    children: [
                      Icon(Icons.sort_rounded, color: accent, size: 23),
                      SizedBox(width: 10),
                      Text(
                        'Sort Cryptocurrencies',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  _sortOption(
                    context,
                    sheetSetState,
                    'Market Cap Rank',
                    'Highest market cap first',
                    Icons.trending_up_rounded,
                    CoinSort.marketCap,
                  ),

                  _sortOption(
                    context,
                    sheetSetState,
                    'Price: High to Low',
                    'Most expensive first',
                    Icons.arrow_upward_rounded,
                    CoinSort.priceHigh,
                  ),

                  _sortOption(
                    context,
                    sheetSetState,
                    'Price: Low to High',
                    'Lowest price first',
                    Icons.arrow_downward_rounded,
                    CoinSort.priceLow,
                  ),

                  _sortOption(
                    context,
                    sheetSetState,
                    'Top Gainers',
                    'Highest 24h increase first',
                    Icons.trending_up_rounded,
                    CoinSort.topGainers,
                  ),

                  _sortOption(
                    context,
                    sheetSetState,
                    'Top Losers',
                    'Biggest 24h decrease first',
                    Icons.trending_down_rounded,
                    CoinSort.topLosers,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _sortOption(
    BuildContext sheetContext,
    StateSetter sheetSetState,
    String title,
    String subtitle,
    IconData icon,
    CoinSort sort,
  ) {
    final selected = _selectedSort == sort;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSort = sort;
        });

        sheetSetState(() {});

        Navigator.pop(sheetContext);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.10)
              : const Color(0xFF24262C),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.04),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? accent : secondaryText, size: 21),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: selected ? accent : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: secondaryText, fontSize: 10),
                  ),
                ],
              ),
            ),

            if (selected)
              const Icon(Icons.check_circle_rounded, color: accent, size: 20),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // CONTENT
  // --------------------------------------------------

  Widget _buildContent(
    CryptoViewModel viewModel,
    List<CryptoCoinModel> displayCoins,
    bool isSearching,
  ) {
    if (viewModel.isLoading && viewModel.coins.isEmpty) {
      return _buildLoading();
    }

    if (viewModel.errorMessage != null && viewModel.coins.isEmpty) {
      return _buildError(viewModel);
    }

    if (viewModel.isSearching) {
      return _buildLoading();
    }

    if (isSearching && displayCoins.isEmpty) {
      return _buildEmptySearch();
    }

    if (displayCoins.isEmpty) {
      return _buildEmptyMarket();
    }

    return RefreshIndicator(
      color: accent,
      backgroundColor: cardColor,
      onRefresh: _refreshMarkets,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        children: [
          _buildSectionHeader(
            isSearching ? 'Search Results' : 'Top Cryptocurrencies',
            '${displayCoins.length} coins',
          ),

          const SizedBox(height: 15),

          ...List.generate(displayCoins.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: _buildCoinCard(context, displayCoins[index], index),
            );
          }),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SECTION HEADER
  // --------------------------------------------------

  Widget _buildSectionHeader(String title, String subtitle) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Text(
          subtitle,
          style: const TextStyle(color: secondaryText, fontSize: 11),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // COIN CARD
  // --------------------------------------------------

  Widget _buildCoinCard(BuildContext context, CryptoCoinModel coin, int index) {
    final isPositive = coin.priceChangePercentage24h >= 0;

    final changeColor = isPositive
        ? const Color(0xFF00C087)
        : const Color(0xFFFF5B65);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 250 + (index * 35)),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openCoinDetails(context, coin),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.045)),
            ),
            child: Row(
              children: [
                // Rank
                SizedBox(
                  width: 25,
                  child: Text(
                    '#${coin.marketCapRank}',
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(width: 9),

                // Coin image
                ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: Image.network(
                    coin.image,
                    width: 43,
                    height: 43,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) {
                      return Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.currency_bitcoin_rounded,
                          color: accent,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 12),

                // Name and symbol
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coin.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        coin.symbol.toUpperCase(),
                        style: const TextStyle(
                          color: secondaryText,
                          fontSize: 10,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 6),

                // Price and percentage
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatCurrency(coin.currentPrice),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: changeColor.withValues(alpha: 0.11),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isPositive
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            color: changeColor,
                            size: 10,
                          ),

                          const SizedBox(width: 3),

                          Text(
                            '${coin.priceChangePercentage24h.abs().toStringAsFixed(2)}%',
                            style: TextStyle(
                              color: changeColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 5),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white24,
                  size: 19,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // COIN DETAILS NAVIGATION
  // --------------------------------------------------

  void _openCoinDetails(BuildContext context, CryptoCoinModel coin) {
    widget.onCoinTap?.call(coin);

    final apiClient = context.read<ApiClient>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CoinDetailScreen(
          coinId: coin.id,
          viewModel: CoinDetailViewModel(CoinDetailRepository(apiClient)),
          watchlistViewModel: context.read<WatchlistViewModel>(),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // LOADING
  // --------------------------------------------------

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(color: accent, strokeWidth: 2.5),
    );
  }

  // --------------------------------------------------
  // ERROR
  // --------------------------------------------------

  Widget _buildError(CryptoViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.white38, size: 48),

            const SizedBox(height: 15),

            const Text(
              'Unable to load market data',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              viewModel.errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: secondaryText, fontSize: 12),
            ),

            const SizedBox(height: 18),

            ElevatedButton.icon(
              onPressed: viewModel.isLoading ? null : _refreshMarkets,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY STATES
  // --------------------------------------------------

  Widget _buildEmptySearch() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, color: Colors.white30, size: 55),
          SizedBox(height: 14),
          Text(
            'No cryptocurrencies found',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Try another coin name or symbol.',
            style: TextStyle(color: secondaryText, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyMarket() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.currency_bitcoin_rounded,
            color: Colors.white30,
            size: 48,
          ),
          const SizedBox(height: 12),
          const Text(
            'No coins match this filter',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedFilter = CoinFilter.all;
                _selectedSort = CoinSort.marketCap;
              });
            },
            child: const Text('Reset Filters', style: TextStyle(color: accent)),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // CURRENCY FORMAT
  // --------------------------------------------------

  String _formatCurrency(double value) {
    if (value >= 1000000000) {
      return '\$${(value / 1000000000).toStringAsFixed(2)}B';
    }

    if (value >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(2)}M';
    }

    if (value >= 1000) {
      return '\$${(value / 1000).toStringAsFixed(2)}K';
    }

    return '\$${value.toStringAsFixed(value < 1 ? 6 : 2)}';
  }
}
