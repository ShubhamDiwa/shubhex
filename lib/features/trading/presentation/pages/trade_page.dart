import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/data/trading_store.dart';
import '../../../../app/theme/quote_format.dart';
import '../../../market/domain/repositories/market_repository.dart';
import '../../../market/presentation/bloc/market_bloc.dart';
import '../../../market/presentation/bloc/market_state.dart';

class TradePage extends StatefulWidget {
  final String? symbol;

  const TradePage({super.key, this.symbol});

  static void open(BuildContext context, String symbol) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Order ticket')),
          body: TradePage(symbol: symbol),
        ),
      ),
    );
  }

  @override
  State<TradePage> createState() => _TradePageState();
}

class _TradePageState extends State<TradePage> {
  late String? _symbol = widget.symbol;
  OrderSide _side = OrderSide.buy;
  String _input = '';
  String? _error;
  bool _saving = false;

  int? get _quantity {
    final input = _input.trim();
    return RegExp(r'^\d+$').hasMatch(input) ? int.tryParse(input) : null;
  }

  Future<void> _submit() async {
    if (_saving) return;
    final quantity = _quantity;
    if (quantity == null || quantity == 0) {
      setState(() => _error = 'Enter a positive whole number of shares.');
      return;
    }

    final quote = context.read<MarketRepository>().getQuote(_symbol!);
    if (quote == null) {
      setState(() => _error = 'Price unavailable. Try again shortly.');
      return;
    }

    final order = TradeOrder(
      quote.symbol,
      _side,
      quantity,
      quote.ltpInPaise,
      DateTime.now(),
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<TradingStore>().placeOrder(order);
      if (!mounted) return;
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => _ConfirmationPage(order: order),
        ),
      );
    } on TradeException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stocks = context.read<MarketRepository>().stocks;
    final store = context.read<TradingStore>();
    final symbol = _symbol;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Market order',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton.icon(
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _OrderHistory(orders: store.orders),
                      ),
                    ),
                icon: const Icon(Icons.history),
                label: const Text('Orders'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: symbol,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Stock'),
            items: [
              for (final stock in stocks)
                DropdownMenuItem(
                  value: stock.symbol,
                  child: Text(stock.symbol),
                ),
            ],
            onChanged: _saving
                ? null
                : (symbol) => setState(() {
                    _symbol = symbol;
                    _error = null;
                  }),
          ),
          const SizedBox(height: 16),
          SegmentedButton<OrderSide>(
            segments: const [
              ButtonSegment(value: OrderSide.buy, label: Text('Buy')),
              ButtonSegment(value: OrderSide.sell, label: Text('Sell')),
            ],
            selected: {_side},
            onSelectionChanged: _saving
                ? null
                : (side) => setState(() {
                    _side = side.single;
                    _error = null;
                  }),
          ),
          const SizedBox(height: 16),
          TextField(
            enabled: !_saving,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            onChanged: (value) => setState(() {
              _input = value;
              _error = null;
            }),
            decoration: InputDecoration(
              labelText: 'Quantity',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 16),
          BlocSelector<MarketBloc, MarketState, int?>(
            selector: (state) => state.quotes[symbol]?.ltpInPaise,
            builder: (context, price) {
              final quantity = _quantity;
              final value =
                  price != null &&
                      quantity != null &&
                      quantity <= 0x7FFFFFFFFFFFFFFF ~/ price
                  ? rupees(price * quantity)
                  : '—';
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _OrderDetail(
                        'Live price',
                        price == null ? '—' : rupees(price),
                      ),
                      _OrderDetail('Estimated value', value),
                      _OrderDetail('Available cash', rupees(store.balance)),
                      if (_side == OrderSide.sell)
                        _OrderDetail(
                          'Shares held',
                          '${store.holdings[symbol]?.quantity ?? 0}',
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: symbol == null || _saving ? null : _submit,
            child: Text(
              _saving
                  ? 'Submitting…'
                  : _side == OrderSide.buy
                  ? 'Place buy order'
                  : 'Place sell order',
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderDetail extends StatelessWidget {
  final String label;
  final String value;

  const _OrderDetail(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Flexible(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}

class _ConfirmationPage extends StatelessWidget {
  final TradeOrder order;

  const _ConfirmationPage({required this.order});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Order filled')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(order.symbol, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        _OrderDetail('Side', order.side == OrderSide.buy ? 'Buy' : 'Sell'),
        _OrderDetail('Shares', '${order.quantity}'),
        _OrderDetail('Fill price', rupees(order.price)),
        _OrderDetail('Total', rupees(order.value)),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    ),
  );
}

class _OrderHistory extends StatelessWidget {
  final List<TradeOrder> orders;

  const _OrderHistory({required this.orders});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Order history')),
    body: orders.isEmpty
        ? const Center(child: Text('No orders yet'))
        : ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[orders.length - 1 - index];
              final side = order.side == OrderSide.buy ? 'Buy' : 'Sell';
              final date = MaterialLocalizations.of(
                context,
              ).formatShortDate(order.filledAt);
              return ListTile(
                title: Text('${order.symbol} · $side'),
                subtitle: Text(
                  '${order.quantity} × ${rupees(order.price)} · $date',
                ),
                trailing: Text(rupees(order.value)),
              );
            },
          ),
  );
}
