import 'dart:async';

import '../../data/datasources/mock_market_data_source.dart';
import '../../data/datasources/stock_catalogue.dart';
import '../../domain/entities/stock.dart';
import '../../domain/entities/stock_quote.dart';
import '../../domain/repositories/market_repository.dart';

class MarketRepositoryImpl implements MarketRepository {
  final MockMarketDataSource _dataSource;

  MarketRepositoryImpl(this._dataSource);

  @override
  List<Stock> get stocks => StockCatalogue.stocks;

  @override
  Map<String, StockQuote> get latestQuotes => _dataSource.latestQuotes;

  @override
  StockQuote? getQuote(String symbol) => latestQuotes[symbol];

  @override
  Stream<StockQuote> get quoteUpdates => _dataSource.quoteUpdates;

  @override
  Stream<StockQuote> watchQuote(String symbol) {
    return Stream<StockQuote>.multi((controller) {
      final currentQuote = getQuote(symbol);

      if (currentQuote != null) {
        controller.add(currentQuote);
      }

      final subscription = quoteUpdates
          .where((quote) => quote.symbol == symbol)
          .listen(
            controller.add,
            onError: controller.addError,
            onDone: controller.close,
          );

      controller.onCancel = subscription.cancel;
    });
  }
}
