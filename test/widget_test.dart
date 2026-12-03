import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart' show ChangeNotifierProvider;
import 'package:shubex/app/data/trading_store.dart';
import 'package:shubex/features/market/data/datasources/mock_market_data_source.dart';
import 'package:shubex/features/market/domain/repositories/market_repository.dart';
import 'package:shubex/features/market/domain/repositories/market_repository_impl.dart';
import 'package:shubex/main.dart';

void main() {
  testWidgets(
    'Watchlist opens a prefilled trade and holdings reflect the fill',
    (tester) async {
      final store = TradingStore();
      final source = MockMarketDataSource();
      final repository = MarketRepositoryImpl(source);

      await tester.pumpWidget(
        ChangeNotifierProvider<TradingStore>.value(
          value: store,
          child: RepositoryProvider<MarketRepository>.value(
            value: repository,
            child: const ShubexApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.text('SHUBEX'))).brightness,
        Brightness.dark,
      );

      await tester.tap(find.byTooltip('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.text('SHUBEX'))).brightness,
        Brightness.light,
      );

      await tester.tap(find.byTooltip('Add stocks'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('RELIANCE'));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(store.watchlists.single.symbols, ['RELIANCE']);

      await tester.tap(find.text('RELIANCE'));
      await tester.pumpAndSettle();
      expect(find.text('Order ticket'), findsOneWidget);
      expect(find.text('RELIANCE'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '1.5');
      await tester.tap(find.text('Place buy order'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a positive whole number of shares.'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), '99999');
      await tester.tap(find.text('Place buy order'));
      await tester.pumpAndSettle();
      expect(find.text('Insufficient wallet balance.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '2');
      await tester.tap(find.text('Place buy order'));
      await tester.pumpAndSettle();
      expect(find.text('Order filled'), findsOneWidget);
      expect(
        store.balance,
        10000000 - 2 * repository.getQuote('RELIANCE')!.ltpInPaise,
      );

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Holdings'));
      await tester.pumpAndSettle();
      expect(find.text('RELIANCE'), findsOneWidget);

      await tester.tap(find.text('RELIANCE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sell'));
      await tester.enterText(find.byType(TextField), '3');
      await tester.tap(find.text('Place sell order'));
      await tester.pumpAndSettle();
      expect(find.text('You can sell up to 2 shares.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '2');
      await tester.tap(find.text('Place sell order'));
      await tester.pumpAndSettle();
      expect(store.holdings, isEmpty);
      expect(store.balance, 10000000);
      expect(store.orders, hasLength(2));

      await tester.pumpWidget(const SizedBox.shrink());
      await source.dispose();
      store.dispose();
    },
  );
}
