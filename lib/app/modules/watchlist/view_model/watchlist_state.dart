part of 'watchlist_bloc.dart';

abstract class WatchlistState extends Equatable {
  const WatchlistState();

  @override
  List<Object> get props => [];
}

class WatchlistInitial extends WatchlistState {}

class WatchlistLoading extends WatchlistState {}

class WatchlistLoaded extends WatchlistState {
  final List<Stock> stocks;
  final List<String> watchlistNames;
  final String searchQuery;
  final int selectedWatchlistIndex;

  const WatchlistLoaded({
    required this.stocks,
    required this.watchlistNames,
    this.searchQuery = '',
    this.selectedWatchlistIndex = 0,
  });

  String get currentWatchlistName => watchlistNames[selectedWatchlistIndex];
  
  @override
  List<Object> get props => [stocks, watchlistNames, searchQuery, selectedWatchlistIndex];

  WatchlistLoaded copyWith({
    List<Stock>? stocks,
    List<String>? watchlistNames,
    String? searchQuery,
    int? selectedWatchlistIndex,
  }) {
    return WatchlistLoaded(
      stocks: stocks ?? this.stocks,
      watchlistNames: watchlistNames ?? this.watchlistNames,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedWatchlistIndex: selectedWatchlistIndex ?? this.selectedWatchlistIndex,
    );
  }
}

class WatchlistError extends WatchlistState {
  final String message;

  const WatchlistError({required this.message});

  @override
  List<Object> get props => [message];
}
