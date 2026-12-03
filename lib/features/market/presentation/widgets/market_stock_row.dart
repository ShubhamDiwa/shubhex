import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/quote_format.dart';
import '../../domain/entities/stock.dart';
import '../bloc/market_bloc.dart';
import '../bloc/market_state.dart';

class MarketStockRow extends StatelessWidget {
  final Stock stock;
  final VoidCallback? onTap;
  final Widget? actions;

  const MarketStockRow({
    super.key,
    required this.stock,
    this.onTap,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(
        stock.symbol,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(stock.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BlocSelector<MarketBloc, MarketState, (int, int, double)?>(
            selector: (state) {
              final quote = state.quotes[stock.symbol];
              return quote == null
                  ? null
                  : (
                      quote.ltpInPaise,
                      quote.changeInPaise,
                      quote.changePercentage,
                    );
            },
            builder: (context, quote) =>
                quote == null ? const Text('—') : _QuoteCell(quote: quote),
          ),
          ?actions,
        ],
      ),
    );
  }
}

class _QuoteCell extends StatefulWidget {
  final (int, int, double) quote;

  const _QuoteCell({required this.quote});

  @override
  State<_QuoteCell> createState() => _QuoteCellState();
}

class _QuoteCellState extends State<_QuoteCell> {
  int _movement = 0;

  @override
  void didUpdateWidget(covariant _QuoteCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quote.$1 != oldWidget.quote.$1) {
      _movement = widget.quote.$1 - oldWidget.quote.$1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final (price, change, percentage) = widget.quote;
    return TweenAnimationBuilder<double>(
      key: ValueKey(price),
      tween: Tween(begin: _movement == 0 ? 0 : 0.22, end: 0),
      duration: const Duration(milliseconds: 360),
      builder: (context, opacity, child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: movementColor(context, _movement).withValues(alpha: opacity),
          borderRadius: BorderRadius.circular(6),
        ),
        child: child,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(rupees(price)),
          Text(
            '${rupees(change, signed: true)} (${percent(percentage)})',
            style: TextStyle(color: movementColor(context, change)),
          ),
        ],
      ),
    );
  }
}
