import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/data/trading_store.dart';
import '../../../../app/theme/quote_format.dart';
import '../../../market/presentation/bloc/market_bloc.dart';
import '../../../market/presentation/bloc/market_state.dart';
import '../../../trading/presentation/pages/trade_page.dart';

enum _SortBy { profit, symbol, value }

class HoldingsPage extends StatefulWidget {
  const HoldingsPage({super.key});

  @override
  State<HoldingsPage> createState() => _HoldingsPageState();
}

class _HoldingsPageState extends State<HoldingsPage> {
  _SortBy _sort = _SortBy.profit;

  List<String> _sortedSymbols(
    Map<String, Holding> holdings,
    MarketState state,
  ) {
    int metric(String symbol) {
      final holding = holdings[symbol]!;
      final value =
          (state.quotes[symbol]?.ltpInPaise ?? holding.averagePrice) *
          holding.quantity;
      return _sort == _SortBy.profit ? value - holding.cost : value;
    }

    return holdings.keys.toList()..sort((a, b) {
      if (_sort != _SortBy.symbol) {
        final comparison = metric(b).compareTo(metric(a));
        if (comparison != 0) return comparison;
      }
      return a.compareTo(b);
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<TradingStore>();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final holdings = store.holdings;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: _PortfolioSummary(holdings: holdings),
            ),
            if (holdings.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'Your holdings will appear after your first buy.',
                  ),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Holdings',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    DropdownButton<_SortBy>(
                      value: _sort,
                      onChanged: (sort) => setState(() => _sort = sort!),
                      items: const [
                        DropdownMenuItem(
                          value: _SortBy.profit,
                          child: Text('P&L ↓'),
                        ),
                        DropdownMenuItem(
                          value: _SortBy.symbol,
                          child: Text('Symbol A–Z'),
                        ),
                        DropdownMenuItem(
                          value: _SortBy.value,
                          child: Text('Current value ↓'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<MarketBloc, MarketState>(
                  buildWhen: (previous, current) =>
                      _sort != _SortBy.symbol &&
                      !listEquals(
                        _sortedSymbols(holdings, previous),
                        _sortedSymbols(holdings, current),
                      ),
                  builder: (context, _) {
                    final symbols = _sortedSymbols(
                      holdings,
                      context.read<MarketBloc>().state,
                    );
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: symbols.length,
                      findChildIndexCallback: (key) {
                        final index = symbols.indexOf(
                          (key as ValueKey<String>).value,
                        );
                        return index < 0 ? null : index;
                      },
                      itemBuilder: (context, index) {
                        final symbol = symbols[index];
                        return _HoldingRow(
                          key: ValueKey(symbol),
                          symbol: symbol,
                          holding: holdings[symbol]!,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PortfolioSummary extends StatelessWidget {
  final Map<String, Holding> holdings;

  const _PortfolioSummary({required this.holdings});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final totalStyle = textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final detailStyle = textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final invested = holdings.values.fold(
      0,
      (total, holding) => total + holding.cost,
    );
    return BlocSelector<MarketBloc, MarketState, int>(
      selector: (state) => holdings.entries.fold(0, (total, entry) {
        final price = state.quotes[entry.key]?.ltpInPaise;
        return total +
            (price == null ? entry.value.cost : price * entry.value.quantity);
      }),
      builder: (context, current) {
        final profit = current - invested;
        final returnPercent = invested == 0 ? 0 : profit * 100 / invested;
        return SizedBox(
          width: double.infinity,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Portfolio', style: textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _Metric(
                    'Current value',
                    rupees(current),
                    valueStyle: totalStyle,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Metric(
                          'Total invested',
                          rupees(invested),
                          valueStyle: detailStyle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Metric(
                          'Total P&L',
                          '${rupees(profit, signed: true)} (${percent(returnPercent)})',
                          color: movementColor(context, profit),
                          valueStyle: detailStyle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HoldingRow extends StatelessWidget {
  final String symbol;
  final Holding holding;

  const _HoldingRow({super.key, required this.symbol, required this.holding});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => TradePage.open(context, symbol),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(symbol, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _Metric('Shares', '${holding.quantity}'),
                  _Metric('Avg cost', rupees(holding.averagePrice)),
                  BlocSelector<MarketBloc, MarketState, int?>(
                    selector: (state) => state.quotes[symbol]?.ltpInPaise,
                    builder: (context, price) {
                      final value = price == null
                          ? holding.cost
                          : price * holding.quantity;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _Metric('LTP', price == null ? '—' : rupees(price)),
                          _Metric('Current value', rupees(value)),
                          _Profit(value - holding.cost, holding.cost),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Profit extends StatelessWidget {
  final int profit;
  final int cost;

  const _Profit(this.profit, this.cost);

  @override
  Widget build(BuildContext context) => _Metric(
    'P&L',
    '${rupees(profit, signed: true)} (${percent(cost == 0 ? 0 : profit * 100 / cost)})',
    color: movementColor(context, profit),
  );
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final TextStyle? valueStyle;

  const _Metric(this.label, this.value, {this.color, this.valueStyle});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelMedium),
      Text(
        value,
        style: (valueStyle ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
          color: color,
        ),
      ),
    ],
  );
}
