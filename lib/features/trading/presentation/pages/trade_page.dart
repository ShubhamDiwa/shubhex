
import 'package:flutter/material.dart';

class TradePage extends StatelessWidget {
  final String? symbol;

  const TradePage({
    super.key,
    this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        symbol == null
            ? 'Select a stock to trade'
            : 'Trade $symbol',
      ),
    );
  }
}
