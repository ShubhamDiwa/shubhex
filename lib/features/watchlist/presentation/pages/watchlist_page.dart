import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/data/trading_store.dart';
import '../../../market/domain/repositories/market_repository.dart';
import '../../../market/presentation/widgets/market_stock_row.dart';
import '../../../trading/presentation/pages/trade_page.dart';

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key});

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  int _selected = 0;
  bool _saving = false;

  Future<void> _save(List<Watchlist> lists, int selected) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await context.read<TradingStore>().saveWatchlists(lists);
      if (mounted) setState(() => _selected = selected);
    } on TradeException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editName(List<Watchlist> lists, {required bool rename}) async {
    var draft = rename ? lists[_selected].name : '';
    final form = GlobalKey<FormState>();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(rename ? 'Rename watchlist' : 'New watchlist'),
        content: Form(
          key: form,
          child: TextFormField(
            initialValue: draft,
            onChanged: (value) => draft = value,
            autofocus: true,
            maxLength: 30,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (value) {
              final name = value?.trim() ?? '';
              if (name.isEmpty) return 'Enter a name.';
              if (lists.asMap().entries.any(
                (entry) =>
                    (!rename || entry.key != _selected) &&
                    entry.value.name.toLowerCase() == name.toLowerCase(),
              )) {
                return 'That name is already in use.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(context, draft.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (!mounted || name == null) return;
    if (rename) {
      lists[_selected] = Watchlist(name, lists[_selected].symbols);
    } else {
      lists.add(Watchlist(name, []));
    }
    await _save(lists, rename ? _selected : lists.length - 1);
  }

  Future<void> _delete(List<Watchlist> lists) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete watchlist?'),
        content: Text(lists[_selected].name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    lists.removeAt(_selected);
    await _save(lists, 0);
  }

  Future<void> _pickStocks(List<Watchlist> lists, Watchlist list) async {
    final stocks = context.read<MarketRepository>().stocks;
    final selected = list.symbols.toSet();
    final symbols = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => FractionallySizedBox(
          heightFactor: 0.85,
          child: SafeArea(
            child: Column(
              children: [
                Text(
                  'Choose stocks',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (final stock in stocks)
                        CheckboxListTile(
                          title: Text(stock.symbol),
                          subtitle: Text(stock.name),
                          value: selected.contains(stock.symbol),
                          onChanged: (checked) => update(() {
                            if (checked == true) {
                              selected.add(stock.symbol);
                            } else {
                              selected.remove(stock.symbol);
                            }
                          }),
                        ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, selected.toList()),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted && symbols != null) await _updateSymbols(lists, list, symbols);
  }

  Future<void> _updateSymbols(
    List<Watchlist> lists,
    Watchlist list,
    List<String> symbols,
  ) {
    lists[_selected] = Watchlist(list.name, symbols);
    return _save(lists, _selected);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<TradingStore>();
    final stocks = {
      for (final stock in context.read<MarketRepository>().stocks)
        stock.symbol: stock,
    };
    final lists = store.watchlists.toList();
    if (lists.isEmpty) {
      return Center(
        child: FilledButton.icon(
          onPressed: _saving ? null : () => _editName(lists, rename: false),
          icon: const Icon(Icons.add),
          label: const Text('Create watchlist'),
        ),
      );
    }

    final list = lists[_selected];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: DropdownButton<int>(
                  isExpanded: true,
                  value: _selected,
                  onChanged: _saving
                      ? null
                      : (index) => setState(() => _selected = index!),
                  items: [
                    for (var i = 0; i < lists.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(
                          lists[i].name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Add stocks',
                onPressed: _saving ? null : () => _pickStocks(lists, list),
                icon: const Icon(Icons.playlist_add),
              ),
              PopupMenuButton<String>(
                tooltip: 'Manage watchlists',
                enabled: !_saving,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'new', child: Text('New watchlist')),
                  PopupMenuItem(value: 'rename', child: Text('Rename')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
                onSelected: (action) {
                  if (action == 'delete') {
                    _delete(lists);
                  } else {
                    _editName(lists, rename: action == 'rename');
                  }
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: list.symbols.isEmpty
              ? Center(
                  child: TextButton(
                    onPressed: _saving ? null : () => _pickStocks(lists, list),
                    child: const Text('This watchlist is empty. Add stocks'),
                  ),
                )
              : ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  itemCount: list.symbols.length,
                  onReorderItem: (from, to) {
                    final symbols = list.symbols.toList();
                    symbols.insert(to, symbols.removeAt(from));
                    _updateSymbols(lists, list, symbols);
                  },
                  itemBuilder: (context, index) {
                    final symbol = list.symbols[index];
                    return MarketStockRow(
                      key: ValueKey(symbol),
                      stock: stocks[symbol]!,
                      onTap: () => TradePage.open(context, symbol),
                      actions: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Remove $symbol',
                            visualDensity: VisualDensity.compact,
                            onPressed: _saving
                                ? null
                                : () => _updateSymbols(
                                    lists,
                                    list,
                                    list.symbols
                                        .where((item) => item != symbol)
                                        .toList(),
                                  ),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                          if (!_saving)
                            ReorderableDragStartListener(
                              index: index,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 12,
                                ),
                                child: Icon(Icons.drag_handle, size: 20),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
