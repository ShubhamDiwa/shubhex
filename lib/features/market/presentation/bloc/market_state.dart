import 'package:equatable/equatable.dart';

import '../../domain/entities/stock.dart';
import '../../domain/entities/stock_quote.dart';

class MarketState extends Equatable {
  final List<Stock> stocks;
  final Map<String, StockQuote> quotes;
  final bool isLoading;

  const MarketState({
    this.stocks = const [],
    this.quotes = const {},
    this.isLoading = true,
  });

  MarketState copyWith({
    List<Stock>? stocks,
    Map<String, StockQuote>? quotes,
    bool? isLoading,
  }) {
    return MarketState(
      stocks: stocks ?? this.stocks,
      quotes: quotes ?? this.quotes,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [stocks, quotes, isLoading];
}
