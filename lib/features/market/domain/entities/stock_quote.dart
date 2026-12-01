import 'package:equatable/equatable.dart';

class StockQuote extends Equatable {
  final String symbol;
  final int ltpInPaise;
  final int previousCloseInPaise;
  final DateTime updatedAt;

  const StockQuote({
    required this.symbol,
    required this.ltpInPaise,
    required this.previousCloseInPaise,
    required this.updatedAt,
  });

  int get changeInPaise => ltpInPaise - previousCloseInPaise;

  double get changePercentage {
    if (previousCloseInPaise == 0) {
      return 0.0;
    }

    return (changeInPaise / previousCloseInPaise) * 100;
  }

  StockQuote copyWith({int? ltpInPaise, DateTime? updatedAt}) {
    return StockQuote(
      symbol: symbol,
      ltpInPaise: ltpInPaise ?? this.ltpInPaise,
      previousCloseInPaise: previousCloseInPaise,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    symbol,
    ltpInPaise,
    previousCloseInPaise,
    updatedAt,
  ];
}
