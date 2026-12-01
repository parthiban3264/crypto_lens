import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../data/repositories/coin_detail_repository.dart';
import '../viewmodels/coin_detail_viewmodel.dart';
import '../viewmodels/watchlist_viewmodel.dart';
import '../widgets/main_navigation_screen.dart';
import 'coin_detail_screen.dart';
import 'market_screen.dart';

class WatchlistScreen extends StatefulWidget {
  final ApiClient apiClient;

  const WatchlistScreen({super.key, required this.apiClient});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen>
    with SingleTickerProviderStateMixin {
  static const Color background = Color(0xFF101114);
  static const Color cardColor = Color(0xFF1B1D22);
  static const Color accent = Color(0xFFF7931A);
  static const Color secondaryText = Color(0xFF92959F);

  late final AnimationController _entryController;
  late final Animation<double> _entryAnimation;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _entryAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutCubic,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<WatchlistViewModel>().loadWatchlist();
      _entryController.forward();
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          // Background orange glow
          _buildBackgroundGlow(),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),

                Expanded(
                  child: Consumer<WatchlistViewModel>(
                    builder: (context, vm, child) {
                      if (vm.isListLoading && vm.watchlist.isEmpty) {
                        return _buildLoading();
                      }

                      if (vm.errorMessage != null && vm.watchlist.isEmpty) {
                        return _buildError(vm);
                      }

                      if (vm.watchlist.isEmpty) {
                        return _buildEmpty();
                      }

                      return RefreshIndicator(
                        color: accent,
                        backgroundColor: cardColor,
                        onRefresh: vm.loadWatchlist,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                          children: [
                            FadeTransition(
                              opacity: _entryAnimation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.12),
                                  end: Offset.zero,
                                ).animate(_entryAnimation),
                                child: _buildSummary(vm.watchlist.length),
                              ),
                            ),

                            const SizedBox(height: 30),

                            _buildSectionHeader(vm.watchlist.length),

                            const SizedBox(height: 16),

                            ...List.generate(vm.watchlist.length, (index) {
                              final coin = vm.watchlist[index];

                              return TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: 1),
                                duration: Duration(
                                  milliseconds: 350 + (index * 65),
                                ),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) {
                                  return Opacity(
                                    opacity: value,
                                    child: Transform.translate(
                                      offset: Offset(0, 20 * (1 - value)),
                                      child: child,
                                    ),
                                  );
                                },
                                child: _buildCoinCard(
                                  coin: coin,
                                  viewModel: vm,
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // BACKGROUND GLOW
  // =========================================================

  Widget _buildBackgroundGlow() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -100,
              child: _blurCircle(size: 270, opacity: 0.13),
            ),
            Positioned(
              top: 300,
              left: -150,
              child: _blurCircle(size: 250, opacity: 0.075),
            ),
            Positioned(
              bottom: 80,
              right: -130,
              child: _blurCircle(size: 230, opacity: 0.06),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blurCircle({required double size, required double opacity}) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 75, sigmaY: 75),
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: accent.withValues(alpha: opacity),
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Watchlist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Keep your favourite coins close.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.48),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          Consumer<WatchlistViewModel>(
            builder: (context, vm, child) {
              return Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
                child: IconButton(
                  onPressed: vm.isListLoading
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          vm.loadWatchlist();
                        },
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SUMMARY CARD
  // =========================================================

  Widget _buildSummary(int count) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(23),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF49301B), Color(0xFF292019), Color(0xFF1B1D22)],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.09),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -25,
            child: Icon(
              Icons.bookmark_rounded,
              size: 115,
              color: Colors.white.withValues(alpha: 0.035),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: accent.withValues(alpha: 0.2)),
                    ),
                    child: const Icon(
                      Icons.bookmark_rounded,
                      color: accent,
                      size: 23,
                    ),
                  ),

                  const Spacer(),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 6,
                          width: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF45D483),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'PERSONAL LIST',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 23),

              const Text(
                'Your Watchlist',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Your favourite cryptocurrencies in one place.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.58),
                  fontSize: 11,
                ),
              ),

              const SizedBox(height: 22),

              Container(height: 1, color: Colors.white.withValues(alpha: 0.09)),

              const SizedBox(height: 17),

              Row(
                children: [
                  Text(
                    count.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      color: accent,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(width: 10),

                  const Text(
                    'Coins saved',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const Spacer(),

                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: accent,
                    size: 18,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SECTION HEADER
  // =========================================================

  Widget _buildSectionHeader(int count) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Saved Assets',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Text(
            '$count coins',
            style: const TextStyle(
              color: secondaryText,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // COIN CARD
  // =========================================================

  Widget _buildCoinCard({
    required dynamic coin,
    required WatchlistViewModel viewModel,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Colors.white.withValues(alpha: 0.055)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: () {
            HapticFeedback.selectionClick();

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CoinDetailScreen(
                  coinId: coin.coinId,
                  viewModel: CoinDetailViewModel(
                    CoinDetailRepository(widget.apiClient),
                  ),
                  watchlistViewModel: viewModel,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            child: Row(
              children: [
                // Coin Image
                Container(
                  height: 48,
                  width: 48,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: accent.withValues(alpha: 0.18)),
                  ),
                  child: ClipOval(
                    child: coin.coinImage.toString().isNotEmpty
                        ? Image.network(
                            coin.coinImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) {
                              return _coinFallback();
                            },
                          )
                        : _coinFallback(),
                  ),
                ),

                const SizedBox(width: 13),

                // Coin Information
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coin.coinName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.055),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              coin.coinSymbol.toString().toUpperCase(),
                              style: const TextStyle(
                                color: secondaryText,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),

                          const SizedBox(width: 7),

                          const Icon(
                            Icons.bookmark_rounded,
                            size: 12,
                            color: accent,
                          ),

                          const SizedBox(width: 4),

                          const Text(
                            'Saved',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Remove Button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _removeCoin(coin: coin, viewModel: viewModel),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 37,
                      width: 37,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF5252).withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.bookmark_remove_rounded,
                        color: Color(0xFFFF7777),
                        size: 19,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 5),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white30,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _coinFallback() {
    return Container(
      color: accent.withValues(alpha: 0.10),
      child: const Center(
        child: Icon(Icons.currency_bitcoin_rounded, color: accent, size: 27),
      ),
    );
  }

  // =========================================================
  // REMOVE COIN
  // =========================================================

  Future<void> _removeCoin({
    required dynamic coin,
    required WatchlistViewModel viewModel,
  }) async {
    HapticFeedback.mediumImpact();

    final success = await viewModel.removeCoin(coin.coinId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        content: Row(
          children: [
            Icon(
              success
                  ? Icons.check_circle_rounded
                  : Icons.error_outline_rounded,
              color: success ? const Color(0xFF45D483) : Colors.redAccent,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                success
                    ? '${coin.coinName} removed from watchlist'
                    : viewModel.errorMessage ?? 'Unable to remove coin',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // LOADING
  // =========================================================

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: accent, strokeWidth: 2.5),
          SizedBox(height: 16),
          Text(
            'Loading your watchlist...',
            style: TextStyle(color: secondaryText, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmpty() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 105,
              width: 105,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.08),
                border: Border.all(color: accent.withValues(alpha: 0.16)),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.08),
                    blurRadius: 35,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.bookmark_border_rounded,
                color: accent,
                size: 45,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Your watchlist is empty',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 9),

            const Text(
              'Discover cryptocurrencies and save\nyour favourites here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryText, fontSize: 12, height: 1.7),
            ),

            const SizedBox(height: 22),

            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MainNavigationScreen(
                        apiClient: context.read<ApiClient>(),
                        marketScreen: const MarketScreen(),
                      ),
                    ),
                    (route) => false,
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accent.withValues(alpha: 0.20)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_rounded, color: accent, size: 15),
                      SizedBox(width: 8),
                      Text(
                        'Explore Markets',
                        style: TextStyle(
                          color: accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildError(WatchlistViewModel vm) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 75,
              width: 75,
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: Colors.redAccent,
                size: 35,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Unable to load watchlist',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Something went wrong. Please try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryText, fontSize: 12),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: vm.loadWatchlist,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
