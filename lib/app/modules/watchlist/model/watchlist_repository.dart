import 'dart:async';
import 'dart:convert';
import 'package:flutter/rendering.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:get_it/get_it.dart';
import '../../../utils/manager/api_controller.dart';
import '../../../utils/manager/storage_manager.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/extensions/iterable_extensions.dart';
import '../../../core/models/stock.dart';

class WatchlistRepository {
  List<Stock>? _cachedWatchlist;
  WebSocketChannel? _channel;
  final StreamController<List<Stock>> _controller = StreamController<List<Stock>>.broadcast();

  final _api = GetIt.I<APIController>();
  final _storage = GetIt.I<StorageManager>();

  static String _idsKey(int index) => 'watchlist_ids_$index';
  static String _nameKey(int index) => 'watchlist_name_$index';
  static String _offlineDataKey(int index) => 'offline_stocks_data_$index';
  static const String _selectedIndexKey = 'selected_watchlist_index';

  Future<List<Stock>> getWatchlist({int index = 0}) async {
    // Each watchlist index fetches a different page to ensure unique stocks
    final page = index + 1;
    final url = '${APIConstants.baseUrl}${APIConstants.marketsEndpoint}?vs_currency=usd&order=market_cap_desc&per_page=20&page=$page&sparkline=false';

    try {
      final response = await _api.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        await _storage.setString(_offlineDataKey(index), json.encode(data));
        final orderedStocks = _processWatchlistOrder(data.map((json) => Stock.fromJson(json)).toList(), index: index);
        _subscribeToWebSocket(orderedStocks);
        return orderedStocks;
      }
      final offlineStocks = await _loadOfflineData(index: index);
      _subscribeToWebSocket(offlineStocks);
      return offlineStocks;
    } catch (e) {
      final offlineStocks = await _loadOfflineData(index: index);
      _subscribeToWebSocket(offlineStocks);
      return offlineStocks;
    }
  }

  Future<List<Stock>> _loadOfflineData({int index = 0}) async {
    final cachedData = _storage.getString(_offlineDataKey(index));
    if (cachedData == null) {
       if (_cachedWatchlist != null) return _cachedWatchlist!;
       throw Exception('No data available offline.');
    }
    final List<dynamic> data = json.decode(cachedData);
    return _processWatchlistOrder(data.map((json) => Stock.fromJson(json)).toList(), index: index);
  }

  List<Stock> _processWatchlistOrder(List<Stock> fetchedStocks, {int index = 0}) {
    final savedIds = _storage.getStringList(_idsKey(index));
    if (savedIds == null || savedIds.isEmpty) {
      _cachedWatchlist = fetchedStocks;
      return fetchedStocks;
    }

    // SIMPLIFIED: Build list based on saved order, then add remaining new items
    final ordered = savedIds
        .map((id) => fetchedStocks.safeFirstWhere((s) => s.id == id))
        .whereType<Stock>()
        .toList();

    final remaining = fetchedStocks.where((s) => !savedIds.contains(s.id));
    _cachedWatchlist = [...ordered, ...remaining];
    
    return _cachedWatchlist!;
  }

  Stream<List<Stock>> getWatchlistStream() {
    return _controller.stream;
  }

  void _subscribeToWebSocket(List<Stock> currentStocks) {
    _channel?.sink.close();
    if (currentStocks.isEmpty) return;

    final streams = currentStocks.map((s) => '${s.symbol.toLowerCase()}usdt@ticker').join('/');
    _channel = WebSocketChannel.connect(Uri.parse('${APIConstants.wsUrl}?streams=$streams'));

    _channel!.stream.listen((message) {
      final data = json.decode(message)['data'];
      _updateStockPrices(data);
    }, onError: (err) => debugPrint('WS Error: $err'));
  }

  void _updateStockPrices(Map<String, dynamic> data) {
    if (_cachedWatchlist == null) return;

    final symbol = (data['s'] as String).replaceFirst('USDT', '');
    final newPrice = double.tryParse(data['c'] ?? '0') ?? 0.0;
    final change = double.tryParse(data['p'] ?? '0') ?? 0.0;
    final percent = double.tryParse(data['P'] ?? '0') ?? 0.0;

    bool hasChanged = false;
    final updatedList = _cachedWatchlist!.map((stock) {
      if (stock.symbol == symbol) {
        hasChanged = true;
        return stock.copyWith(
          price: newPrice,
          change: change,
          changePercent: percent,
          isPositive: change >= 0,
        );
      }
      return stock;
    }).toList();

    if (hasChanged) {
      _cachedWatchlist = updatedList;
      _controller.add(_cachedWatchlist!);
    }
  }

  Future<void> saveWatchlist(List<Stock> stocks, {int index = 0}) async {
    _cachedWatchlist = List.from(stocks);
    _controller.add(_cachedWatchlist!);
    await _storage.setStringList(_idsKey(index), stocks.map((s) => s.id).toList());
    _subscribeToWebSocket(_cachedWatchlist!);
  }

  Future<void> saveWatchlistName(String name, {int index = 0}) async => await _storage.setString(_nameKey(index), name);
  Future<String?> getWatchlistName({int index = 0}) async => _storage.getString(_nameKey(index));

  Future<void> saveSelectedIndex(int index) async => await _storage.setInt(_selectedIndexKey, index);
  Future<int?> getSelectedIndex() async => _storage.getInt(_selectedIndexKey);

  void dispose() {
    _channel?.sink.close();
    _controller.close();
  }
}
