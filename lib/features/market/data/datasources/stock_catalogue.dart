import '../../domain/entities/stock.dart';
import '../../domain/entities/stock_quote.dart';

class StockCatalogue {
  StockCatalogue._();

  static const List<Stock> stocks = [
    Stock(symbol: 'RELIANCE', name: 'Reliance Industries'),
    Stock(symbol: 'TCS', name: 'Tata Consultancy Services'),
    Stock(symbol: 'INFY', name: 'Infosys'),
    Stock(symbol: 'HDFCBANK', name: 'HDFC Bank'),
    Stock(symbol: 'ICICIBANK', name: 'ICICI Bank'),
    Stock(symbol: 'SBIN', name: 'State Bank of India'),
    Stock(symbol: 'ITC', name: 'ITC Limited'),
    Stock(symbol: 'LT', name: 'Larsen & Toubro'),
    Stock(symbol: 'BHARTIARTL', name: 'Bharti Airtel'),
    Stock(symbol: 'AXISBANK', name: 'Axis Bank'),
  ];

  static const Map<String, int> initialPricesInPaise = {
    'RELIANCE': 148520,
    'TCS': 385050,
    'INFY': 152075,
    'HDFCBANK': 172540,
    'ICICIBANK': 128060,
    'SBIN': 80525,
    'ITC': 42580,
    'LT': 354030,
    'BHARTIARTL': 168045,
    'AXISBANK': 115020,
  };

  static Map<String, StockQuote> createInitialQuotes() {
    final now = DateTime.now();

    return {
      for (final stock in stocks)
        stock.symbol: StockQuote(
          symbol: stock.symbol,
          ltpInPaise: initialPricesInPaise[stock.symbol]!,
          previousCloseInPaise: initialPricesInPaise[stock.symbol]!,
          updatedAt: now,
        ),
    };
  }
}
