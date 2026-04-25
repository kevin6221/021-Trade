import 'package:equatable/equatable.dart';
import '../../utils/helpers/json_parser.dart';

enum Exchange { nse, bse, idx }

class Stock extends Equatable {
  final String id;
  final String symbol;
  final String name;
  final Exchange exchange;
  final String type;
  final double price;
  final double change;
  final double changePercent;
  final bool isPositive;
  final String? logoUrl;

  const Stock({
    required this.id,
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.type,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.isPositive,
    this.logoUrl,
  });

  factory Stock.fromJson(Map<String, dynamic> json) {
    final priceChange = JSONParser.toDouble(json['price_change_24h']);
    return Stock(
      id: JSONParser.toStringValue(json['id']),
      symbol: JSONParser.toStringValue(json['symbol']).toUpperCase(),
      name: JSONParser.toStringValue(json['name']),
      exchange: Exchange.nse,
      type: 'Crypto',
      price: JSONParser.toDouble(json['current_price']),
      change: priceChange,
      changePercent: JSONParser.toDouble(json['price_change_percentage_24h']),
      isPositive: priceChange >= 0,
      logoUrl: json['image'] as String?,
    );
  }

  Stock copyWith({
    String? id,
    String? symbol,
    String? name,
    Exchange? exchange,
    String? type,
    double? price,
    double? change,
    double? changePercent,
    bool? isPositive,
    String? logoUrl,
  }) {
    return Stock(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      exchange: exchange ?? this.exchange,
      type: type ?? this.type,
      price: price ?? this.price,
      change: change ?? this.change,
      changePercent: changePercent ?? this.changePercent,
      isPositive: isPositive ?? this.isPositive,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }

  @override
  List<Object?> get props => [
        id,
        symbol,
        name,
        exchange,
        type,
        price,
        change,
        changePercent,
        isPositive,
        logoUrl,
      ];
}
