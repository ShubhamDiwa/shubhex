import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/stock_quote.dart';
import '../../domain/repositories/market_repository.dart';
import 'market_event.dart';
import 'market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final MarketRepository _repository;

  StreamSubscription<StockQuote>? _subscription;

  MarketBloc(this._repository) : super(const MarketState()) {
    on<MarketStarted>(_onStarted);
    on<MarketQuoteUpdated>(_onQuoteUpdated);
  }

  void _onStarted(MarketStarted event, Emitter<MarketState> emit) {
    if (_subscription != null) return;

    emit(
      state.copyWith(
        stocks: _repository.stocks,
        quotes: _repository.latestQuotes,
        isLoading: false,
      ),
    );

    _subscription = _repository.quoteUpdates.listen((quote) {
      add(MarketQuoteUpdated(quote));
    });
  }

  void _onQuoteUpdated(MarketQuoteUpdated event, Emitter<MarketState> emit) {
    final updatedQuotes = Map<String, StockQuote>.of(state.quotes);

    updatedQuotes[event.quote.symbol] = event.quote;

    emit(state.copyWith(quotes: Map.unmodifiable(updatedQuotes)));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
