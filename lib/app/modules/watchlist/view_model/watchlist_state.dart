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
  final String watchlistName;
  final String searchQuery;

  const WatchlistLoaded({
    required this.stocks,
    this.watchlistName = 'Watchlist 1',
    this.searchQuery = '',
  });
  
  @override
  List<Object> get props => [stocks, watchlistName, searchQuery];

  WatchlistLoaded copyWith({
    List<Stock>? stocks,
    String? watchlistName,
    String? searchQuery,
  }) {
    return WatchlistLoaded(
      stocks: stocks ?? this.stocks,
      watchlistName: watchlistName ?? this.watchlistName,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class WatchlistError extends WatchlistState {
  final String message;

  const WatchlistError({required this.message});

  @override
  List<Object> get props => [message];
}
