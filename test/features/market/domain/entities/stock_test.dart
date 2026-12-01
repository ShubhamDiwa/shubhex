import 'package:flutter_test/flutter_test.dart';
import 'package:shubex/features/market/domain/entities/stock.dart';

void main() {
  group('Stock', () {
    test('should default exchange to NSE', () {
      const stock = Stock(symbol: 'TCS', name: 'Tata Consultancy Services');

      expect(stock.exchange, 'NSE');
    });

    test('should support value-based equality', () {
      const stock1 = Stock(symbol: 'TCS', name: 'Tata Consultancy Services');

      final stock2 = Stock(symbol: 'TCS', name: 'Tata Consultancy Services');

      expect(identical(stock1, stock2), isFalse);
      expect(stock1, equals(stock2));
      expect(stock1.hashCode, stock2.hashCode);
    });

    test('should not equal a different stock', () {
      const stock1 = Stock(symbol: 'TCS', name: 'Tata Consultancy Services');

      const stock2 = Stock(symbol: 'INFY', name: 'Infosys');

      expect(stock1, isNot(equals(stock2)));
    });
  });
}
