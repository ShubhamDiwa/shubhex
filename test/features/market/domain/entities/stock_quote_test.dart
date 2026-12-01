import 'package:flutter_test/flutter_test.dart';
import 'package:shubex/features/market/domain/entities/stock_quote.dart';

void main() {
  group('StockQuote', () {
    late StockQuote quote;

    setUp(() {
      quote = StockQuote(
        symbol: 'RELIANCE',
        ltpInPaise: 105000,
        previousCloseInPaise: 100000,
        updatedAt: DateTime(2026, 1, 1),
      );
    });

    test('should calculate positive price change', () {
      expect(quote.changeInPaise, 5000);
      expect(quote.changePercentage, closeTo(5.0, 0.000001));
    });

    test('should calculate negative price change', () {
      final updatedQuote = quote.copyWith(ltpInPaise: 95000);

      expect(updatedQuote.changeInPaise, -5000);
      expect(updatedQuote.changePercentage, closeTo(-5.0, 0.000001));
    });

    test('should calculate zero price change', () {
      final updatedQuote = quote.copyWith(ltpInPaise: 100000);

      expect(updatedQuote.changeInPaise, 0);
      expect(updatedQuote.changePercentage, 0.0);
    });

    test('should handle zero previous close', () {
      final zeroCloseQuote = StockQuote(
        symbol: 'RELIANCE',
        ltpInPaise: 100000,
        previousCloseInPaise: 0,
        updatedAt: DateTime(2026, 1, 1),
      );

      expect(zeroCloseQuote.changePercentage, 0.0);
    });

    test('should preserve exact monetary precision', () {
      final updatedQuote = quote.copyWith(ltpInPaise: 100001);

      expect(updatedQuote.changeInPaise, 1);
    });

    test('copyWith should not modify original quote', () {
      final updatedQuote = quote.copyWith(ltpInPaise: 110000);

      expect(quote.ltpInPaise, 105000);
      expect(updatedQuote.ltpInPaise, 110000);
    });

    test('copyWith should preserve unchanged properties', () {
      final updatedQuote = quote.copyWith(ltpInPaise: 110000);

      expect(updatedQuote.symbol, quote.symbol);
      expect(updatedQuote.previousCloseInPaise, quote.previousCloseInPaise);
      expect(updatedQuote.updatedAt, quote.updatedAt);
    });

    test('should support value-based equality', () {
      expect(quote.copyWith(), equals(quote));
    });

    test('different prices should produce unequal quotes', () {
      final updatedQuote = quote.copyWith(ltpInPaise: 110000);

      expect(updatedQuote, isNot(equals(quote)));
    });

    test('copyWith should update timestamp', () {
      final newTime = DateTime(2026, 1, 2);

      final updatedQuote = quote.copyWith(updatedAt: newTime);

      expect(updatedQuote.updatedAt, newTime);
      expect(quote.updatedAt, DateTime(2026, 1, 1));
    });
  });
}
