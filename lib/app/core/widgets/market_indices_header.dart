import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../modules/watchlist/view_model/watchlist_bloc.dart';
import '../models/stock.dart';

class MarketIndicesHeader extends StatelessWidget {
  const MarketIndicesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, state) {
        Stock? stock1;
        Stock? stock2;

        if (state is WatchlistLoaded && state.stocks.isNotEmpty) {
          stock1 = state.stocks[0];
          if (state.stocks.length > 1) {
            stock2 = state.stocks[1];
          }
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(color: Colors.white),
          child: Row(
            children: [
              Expanded(
                child: _buildIndexItem(
                  stock1?.symbol ?? 'SENSEX',
                  stock1?.price.toStringAsFixed(2) ?? '1,225.55',
                  '${stock1?.change.toStringAsFixed(2) ?? "144.50"} (${stock1?.changePercent.toStringAsFixed(2) ?? "13.3"}%)',
                  stock1?.isPositive ?? true,
                  subTitle: stock1 != null ? 'CRYPTO' : 'BSE',
                ),
              ),
              Container(
                height: 30,
                width: 1,
                color: Colors.grey[300],
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              Expanded(
                child: _buildIndexItem(
                  stock2?.symbol ?? 'NIFTY BANK',
                  stock2?.price.toStringAsFixed(2) ?? '54,169.45',
                  '${stock2?.change.toStringAsFixed(2) ?? "-17.45"} (${stock2?.changePercent.toStringAsFixed(2) ?? "-0.03"}%)',
                  stock2?.isPositive ?? false,
                  showArrow: true,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIndexItem(
    String title,
    String value,
    String change,
    bool isPositive, {
    String? subTitle,
    bool showArrow = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  if (subTitle != null) ...[
                    const SizedBox(width: 4),
                    Text(
                      subTitle,
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      change,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        color: isPositive ? const Color(0xFF00C853) : const Color(0xFFFF5252),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (showArrow)
          Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: Colors.grey[400],
          ),
      ],
    );
  }
}
