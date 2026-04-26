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
    on<ChangeWatchlistIndex>(_onChangeWatchlistIndex);

    _watchlistSubscription = repository.getWatchlistStream().listen((stocks) {
      add(UpdateWatchlistData(stocks: stocks));
    });
  }

  void _onFilterWatchlist(FilterWatchlist event, Emitter<WatchlistState> emit) {
    if (state is WatchlistLoaded) {
      emit((state as WatchlistLoaded).copyWith(searchQuery: event.query));
    }
  }

  Future<void> _onChangeWatchlistIndex(
    ChangeWatchlistIndex event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      if (currentState.selectedWatchlistIndex == event.index) return;
      
      emit(WatchlistLoading());
      
      try {
        final stocks = await repository.getWatchlist(index: event.index);
        // Names are already in state, so we just switch index
        
        emit(currentState.copyWith(
          stocks: stocks,
          selectedWatchlistIndex: event.index,
          searchQuery: '',
        ));
        await repository.saveSelectedIndex(event.index);
      } catch (e) {
        emit(WatchlistError(message: e.toString()));
      }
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
    final savedIndex = await repository.getSelectedIndex();
    final int index = (state is WatchlistLoaded) 
        ? (state as WatchlistLoaded).selectedWatchlistIndex 
        : (savedIndex ?? 0);

    if (state is! WatchlistLoaded) {
      emit(WatchlistLoading());
    }
    try {
      final stocks = await repository.getWatchlist(index: index);
      
      // Load all names
      final List<String> names = [];
      for (int i = 0; i < 3; i++) {
        final savedName = await repository.getWatchlistName(index: i);
        names.add(savedName ?? 'Watchlist ${i + 1}');
      }

      if (state is WatchlistLoaded) {
        emit(
          (state as WatchlistLoaded).copyWith(
            stocks: stocks,
            watchlistNames: names,
          ),
        );
      } else {
        emit(
          WatchlistLoaded(
            stocks: stocks,
            watchlistNames: names,
            selectedWatchlistIndex: index,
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
      // Fetch names and saved index from repository
      final savedIndex = await repository.getSelectedIndex();
      final List<String> names = [];
      for (int i = 0; i < 3; i++) {
        final savedName = await repository.getWatchlistName(index: i);
        names.add(savedName ?? 'Watchlist ${i + 1}');
      }
      emit(
        WatchlistLoaded(
          stocks: event.stocks,
          watchlistNames: names,
          selectedWatchlistIndex: savedIndex ?? 0,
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
      await repository.saveWatchlist(stocks, index: currentState.selectedWatchlistIndex);
    }
  }

  void _onRemoveStock(RemoveStock event, Emitter<WatchlistState> emit) {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      final stocks = List<Stock>.from(currentState.stocks)
        ..removeWhere((stock) => stock.id == event.stockId);
      emit(currentState.copyWith(stocks: stocks));
      repository.saveWatchlist(stocks, index: currentState.selectedWatchlistIndex);
    }
  }

  Future<void> _onUpdateWatchlistName(
    UpdateWatchlistName event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      final names = List<String>.from(currentState.watchlistNames);
      names[currentState.selectedWatchlistIndex] = event.newName;
      
      emit(currentState.copyWith(watchlistNames: names));
      await repository.saveWatchlistName(event.newName, index: currentState.selectedWatchlistIndex);
    }
  }
}
