import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/market_bloc.dart';
import '../bloc/market_state.dart';
import '../widgets/market_stock_row.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MarketView();
  }
}

class MarketView extends StatelessWidget {
  const MarketView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      buildWhen: (previous, current) =>
          previous.stocks != current.stocks ||
          previous.isLoading != current.isLoading,
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: state.stocks.length,
          itemBuilder: (context, index) {
            final stock = state.stocks[index];

            return MarketStockRow(key: ValueKey(stock.symbol), stock: stock);
          },
        );
      },
    );
  }
}
