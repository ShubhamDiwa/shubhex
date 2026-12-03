import 'package:equatable/equatable.dart';

import '../../domain/entities/stock_quote.dart';

abstract class MarketEvent extends Equatable {
  const MarketEvent();

  @override
  List<Object?> get props => [];
}

class MarketStarted extends MarketEvent {
  const MarketStarted();
}

class MarketQuoteUpdated extends MarketEvent {
  final StockQuote quote;

  const MarketQuoteUpdated(this.quote);

  @override
  List<Object?> get props => [quote];
}
