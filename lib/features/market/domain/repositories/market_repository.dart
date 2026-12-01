import '../entities/stock.dart';
import '../entities/stock_quote.dart';

abstract class MarketRepository {
  List<Stock> get stocks;

  Map<String, StockQuote> get latestQuotes;

  StockQuote? getQuote(String symbol);

  Stream<StockQuote> get quoteUpdates;

  Stream<StockQuote> watchQuote(String symbol);
}
