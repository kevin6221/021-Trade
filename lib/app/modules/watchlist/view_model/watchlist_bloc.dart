import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/models/stock.dart';
import '../model/watchlist_repository.dart';

part 'watchlist_event.dart';
part 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final WatchlistRepository repository;
  StreamSubscription? _watchlistSubscription;

  WatchlistBloc({required this.repository}) : super(WatchlistInitial()) {
    on<LoadWatchlist>(_onLoadWatchlist);
    on<ReorderStock>(_onReorderStock);
    on<RemoveStock>(_onRemoveStock);
    on<UpdateWatchlistName>(_onUpdateWatchlistName);
    on<UpdateWatchlistData>(_onUpdateWatchlistData);
    on<FilterWatchlist>(_onFilterWatchlist);

    _watchlistSubscription = repository.getWatchlistStream().listen((stocks) {
      add(UpdateWatchlistData(stocks: stocks));
    });
  }

  void _onFilterWatchlist(FilterWatchlist event, Emitter<WatchlistState> emit) {
    if (state is WatchlistLoaded) {
      emit((state as WatchlistLoaded).copyWith(searchQuery: event.query));
    }
  }

  @override
  Future<void> close() {
    _watchlistSubscription?.cancel();
    repository.dispose();
    return super.close();
  }

  Future<void> _onLoadWatchlist(
    LoadWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is! WatchlistLoaded) {
      emit(WatchlistLoading());
    }
    try {
      final stocks = await repository.getWatchlist();
      final savedName = await repository.getWatchlistName();

      if (state is WatchlistLoaded) {
        emit(
          (state as WatchlistLoaded).copyWith(
            stocks: stocks,
            watchlistName: savedName,
          ),
        );
      } else {
        emit(
          WatchlistLoaded(
            stocks: stocks,
            watchlistName: savedName ?? 'Watchlist 1',
          ),
        );
      }
    } catch (e) {
      if (state is! WatchlistLoaded) {
        emit(WatchlistError(message: e.toString()));
      }
    }
  }

  Future<void> _onUpdateWatchlistData(
    UpdateWatchlistData event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      emit((state as WatchlistLoaded).copyWith(stocks: event.stocks));
    } else {
      final savedName = await repository.getWatchlistName();
      emit(
        WatchlistLoaded(
          stocks: event.stocks,
          watchlistName: savedName ?? 'Watchlist 1',
        ),
      );
    }
  }

  Future<void> _onReorderStock(
    ReorderStock event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      final stocks = List<Stock>.from(currentState.stocks);

      int newIndex = event.newIndex;
      if (event.oldIndex < newIndex) newIndex -= 1;

      final movedItem = stocks.removeAt(event.oldIndex);
      stocks.insert(newIndex, movedItem);

      emit(currentState.copyWith(stocks: stocks));
      await repository.saveWatchlist(stocks);
    }
  }

  void _onRemoveStock(RemoveStock event, Emitter<WatchlistState> emit) {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      final stocks = List<Stock>.from(currentState.stocks)
        ..removeWhere((stock) => stock.id == event.stockId);
      emit(currentState.copyWith(stocks: stocks));
      repository.saveWatchlist(stocks);
    }
  }

  void _onUpdateWatchlistName(
    UpdateWatchlistName event,
    Emitter<WatchlistState> emit,
  ) {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      emit(currentState.copyWith(watchlistName: event.newName));
      repository.saveWatchlistName(event.newName);
    }
  }
}
