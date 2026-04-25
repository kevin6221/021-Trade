import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../view_model/watchlist_bloc.dart';
import '../../../core/widgets/stock_list_tile.dart';
import '../../../core/widgets/market_indices_header.dart';
import '../../../core/widgets/stock_shimmer.dart';
import '../../../core/widgets/no_data_view.dart';
import '../../../utils/extensions/context_extensions.dart';
import '../../../utils/constants/app_design_tokens.dart';

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key});

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const MarketIndicesHeader(),
        _buildSearchBar(),
        _buildWatchlistTabs(),
        const Divider(height: 1, color: AppColors.divider),
        _buildSortBar(),
        const Divider(height: 1, color: AppColors.divider),
        _buildContent(),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (val) => context.read<WatchlistBloc>().add(FilterWatchlist(query: val)),
          decoration: InputDecoration(
            hintText: context.tr('search_hint'),
            hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            icon: const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
            border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      context.read<WatchlistBloc>().add(const FilterWatchlist(query: ''));
                      setState(() {});
                    },
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildWatchlistTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: BlocBuilder<WatchlistBloc, WatchlistState>(
        builder: (context, state) {
          final name = (state is WatchlistLoaded) ? state.watchlistName : 'Watchlist 1';
          return Row(
            children: [
              _buildTab(name, true),
              const SizedBox(width: AppSpacing.l),
              _buildTab('Watchlist 2', false),
              const SizedBox(width: AppSpacing.l),
              _buildTab('Watchlist 3', false),
              const Spacer(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSortBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: 12),
      child: Row(
        children: [
          InkWell(
            onTap: () => context.push('/edit'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.tune, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    context.tr('sort_by'),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: BlocBuilder<WatchlistBloc, WatchlistState>(
        builder: (context, state) {
          if (state is WatchlistLoading && state is! WatchlistLoaded) return const StockShimmer();
          if (state is WatchlistLoaded) return _buildLoadedList(state);
          if (state is WatchlistError) return _buildErrorView();
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoadedList(WatchlistLoaded state) {
    final query = state.searchQuery.toLowerCase();
    final filteredStocks = state.stocks.where((s) {
      return s.name.toLowerCase().contains(query) || s.symbol.toLowerCase().contains(query);
    }).toList();

    if (filteredStocks.isEmpty && query.isNotEmpty) {
      return NoDataView(
        title: context.tr('no_results_title'),
        message: context.tr('no_results_message').replaceFirst('{query}', state.searchQuery),
        iconData: Icons.search_off,
        buttonLabel: context.tr('clear_search'),
        onRetry: () {
          _searchController.clear();
          context.read<WatchlistBloc>().add(const FilterWatchlist(query: ''));
          setState(() {});
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<WatchlistBloc>().add(LoadWatchlist());
        await Future.delayed(const Duration(seconds: 1));
      },
      color: AppColors.primary,
      child: ListView.builder(
        itemCount: filteredStocks.length,
        itemBuilder: (context, index) => StockListTile(stock: filteredStocks[index]),
      ),
    );
  }

  Widget _buildErrorView() {
    return NoDataView(
      title: context.tr('no_data_title'),
      message: context.tr('no_data_message'),
      onRetry: () => context.read<WatchlistBloc>().add(LoadWatchlist()),
    );
  }

  Widget _buildTab(String label, bool isSelected) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        if (isSelected)
          Container(
            height: 3,
            width: 85,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          )
        else
          const SizedBox(height: 3),
      ],
    );
  }
}
