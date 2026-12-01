import 'package:flutter_test/flutter_test.dart';
import 'package:shubex/features/market/data/datasources/mock_market_data_source.dart';

void main() {
  late MockMarketDataSource dataSource;

  setUp(() {
    dataSource = MockMarketDataSource();
  });

  tearDown(() async {
    await dataSource.dispose();
  });

  test('Should contain 10 initial stock quotes', () {
    expect(dataSource.latestQuotes.length, 10);
  });

  test('Should generate live price updates', () async {
    final future = dataSource.quoteUpdates.first;

    dataSource.start(ticksPerSecond: 5);

    final quote = await future.timeout(const Duration(seconds: 2));

    expect(quote.ltpInPaise, greaterThan(0));
  });

  test('Should generate updates for all 10 stocks', () async {
    final future = dataSource.quoteUpdates.take(10).toList();

    dataSource.start(ticksPerSecond: 5);

    final quotes = await future.timeout(const Duration(seconds: 2));

    final symbols = quotes.map((quote) => quote.symbol).toSet();

    expect(symbols.length, 10);
  });

  test('Should reject invalid tick rate', () {
    expect(() => dataSource.start(ticksPerSecond: 0), throwsArgumentError);
  });
}
