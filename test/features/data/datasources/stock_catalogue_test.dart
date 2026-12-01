import 'package:flutter_test/flutter_test.dart';
import 'package:shubex/features/market/data/datasources/stock_catalogue.dart';

void main() {
  group('StockCatalogue', () {
    const expectedSymbols = {
      'RELIANCE',
      'TCS',
      'INFY',
      'HDFCBANK',
      'ICICIBANK',
      'SBIN',
      'ITC',
      'LT',
      'BHARTIARTL',
      'AXISBANK',
    };

    test('should contain exactly 10 stocks', () {
      expect(StockCatalogue.stocks.length, 10);
    });

    test('should contain all required stock symbols', () {
      final symbols = StockCatalogue.stocks
          .map((stock) => stock.symbol)
          .toSet();

      expect(symbols, equals(expectedSymbols));
    });

    test('should not contain duplicate symbols', () {
      final symbols = StockCatalogue.stocks
          .map((stock) => stock.symbol)
          .toSet();

      expect(symbols.length, StockCatalogue.stocks.length);
    });

    test('should have prices for exactly the required stocks', () {
      expect(
        StockCatalogue.initialPricesInPaise.keys.toSet(),
        equals(expectedSymbols),
      );
    });

    test('all initial prices should be positive', () {
      for (final price in StockCatalogue.initialPricesInPaise.values) {
        expect(price, greaterThan(0));
      }
    });

    test('should create initial quotes for all stocks', () {
      final quotes = StockCatalogue.createInitialQuotes();

      expect(quotes.length, 10);
      expect(quotes.keys.toSet(), equals(expectedSymbols));
    });

    test('initial quotes should match catalogue prices', () {
      final quotes = StockCatalogue.createInitialQuotes();

      for (final entry in quotes.entries) {
        expect(entry.value.symbol, entry.key);
        expect(
          entry.value.ltpInPaise,
          StockCatalogue.initialPricesInPaise[entry.key],
        );
      }
    });

    test('initial quotes should have zero daily change', () {
      final quotes = StockCatalogue.createInitialQuotes();

      for (final quote in quotes.values) {
        expect(quote.changeInPaise, 0);
        expect(quote.changePercentage, 0.0);
      }
    });

    test('should create independent quote maps', () {
      final first = StockCatalogue.createInitialQuotes();
      final second = StockCatalogue.createInitialQuotes();

      first.remove('RELIANCE');

      expect(first.length, 9);
      expect(second.length, 10);
      expect(second.containsKey('RELIANCE'), isTrue);
    });
  });
}
