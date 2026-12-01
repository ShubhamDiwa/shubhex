import 'dart:async';
import 'dart:math';

import '../../domain/entities/stock_quote.dart';
import 'stock_catalogue.dart';

class MockMarketDataSource {
  final Random _random = Random();

  final Map<String, StockQuote> _quotes = StockCatalogue.createInitialQuotes();

  final StreamController<StockQuote> _controller =
      StreamController<StockQuote>.broadcast();

  Timer? _timer;

  Stream<StockQuote> get quoteUpdates => _controller.stream;

  Map<String, StockQuote> get latestQuotes => Map.unmodifiable(_quotes);

  void start({int ticksPerSecond = 1}) {
    if (ticksPerSecond < 1 || ticksPerSecond > 1000) {
      throw ArgumentError.value(ticksPerSecond);
    }

    stop();

    _timer = Timer.periodic(
      Duration(milliseconds: 1000 ~/ ticksPerSecond),
      (_) => _generateTicks(),
    );
  }

  void _generateTicks() {
    for (final symbol in _quotes.keys) {
      final oldQuote = _quotes[symbol]!;

      final change = _random.nextInt(201) - 100;

      final newPrice = max(1, oldQuote.ltpInPaise + change);

      final newQuote = oldQuote.copyWith(
        ltpInPaise: newPrice,
        updatedAt: DateTime.now(),
      );

      _quotes[symbol] = newQuote;

      _controller.add(newQuote);
    }
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    stop();
    await _controller.close();
  }
}
