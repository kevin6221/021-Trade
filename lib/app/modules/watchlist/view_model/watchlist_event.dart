part of 'watchlist_bloc.dart';

abstract class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object> get props => [];
}

class LoadWatchlist extends WatchlistEvent {}

class ReorderStock extends WatchlistEvent {
  final int oldIndex;
  final int newIndex;

  const ReorderStock({required this.oldIndex, required this.newIndex});

  @override
  List<Object> get props => [oldIndex, newIndex];
}

class RemoveStock extends WatchlistEvent {
  final String stockId;

  const RemoveStock({required this.stockId});

  @override
  List<Object> get props => [stockId];
}

class UpdateWatchlistName extends WatchlistEvent {
  final String newName;

  const UpdateWatchlistName({required this.newName});

  @override
  List<Object> get props => [newName];
}

class UpdateWatchlistData extends WatchlistEvent {
  final List<Stock> stocks;

  const UpdateWatchlistData({required this.stocks});

  @override
  List<Object> get props => [stocks];
}

class FilterWatchlist extends WatchlistEvent {
  final String query;

  const FilterWatchlist({required this.query});

  @override
  List<Object> get props => [query];
}

class ChangeWatchlistIndex extends WatchlistEvent {
  final int index;

  const ChangeWatchlistIndex({required this.index});

  @override
  List<Object> get props => [index];
}
