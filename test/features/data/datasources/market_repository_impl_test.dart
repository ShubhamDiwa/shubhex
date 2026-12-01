import 'package:flutter_test/flutter_test.dart';
import 'package:shubex/features/market/data/datasources/mock_market_data_source.dart';
import 'package:shubex/features/market/domain/repositories/market_repository_impl.dart';

void main() {
  late MockMarketDataSource dataSource;
  late MarketRepositoryImpl repository;

  setUp(() {
    dataSource = MockMarketDataSource();
    repository = MarketRepositoryImpl(dataSource);
  });

  tearDown(() async {
    await dataSource.dispose();
  });

  test('Should return all 10 stocks', () {
    expect(repository.stocks.length, 10);
  });

  test('Should return correct stock quote', () {
    final quote = repository.getQuote('TCS');

    expect(quote?.symbol, 'TCS');
    expect(quote?.ltpInPaise, 385050);
  });

  test('Should return null for unknown stock', () {
    expect(repository.getQuote('INVALID'), isNull);
  });

  test('Should immediately emit current quote', () async {
    final quote = await repository
        .watchQuote('TCS')
        .first
        .timeout(const Duration(seconds: 2));

    expect(quote, repository.getQuote('TCS'));
  });

  test('Should receive updates for selected stock only', () async {
    final future = repository.watchQuote('TCS').take(3).toList();

    dataSource.start(ticksPerSecond: 5);

    final quotes = await future.timeout(const Duration(seconds: 2));

    expect(quotes.length, 3);
    expect(quotes.every((quote) => quote.symbol == 'TCS'), isTrue);
  });
}
