import 'package:equatable/equatable.dart';

class Stock extends Equatable {
  final String symbol;
  final String name;
  final String exchange;

  const Stock({
    required this.symbol,
    required this.name,
    this.exchange = 'NSE',
  });

  @override
  List<Object?> get props => [symbol, name, exchange];
}
