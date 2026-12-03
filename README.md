# Shubex

Shubex is a Flutter paper-trading app with ten NSE stocks and a simulated wallet that starts at ₹100,000. It uses a local market feed and needs no backend, API keys, or account.

## Run

With Flutter stable (3.44 or newer) and an Android or iOS device or simulator selected:

```sh
flutter pub get
flutter run
```

For the stress setting, run five updates per second per stock:

```sh
flutter run --profile --dart-define=MARKET_TICKS_PER_SECOND=5
```

Run the checks with `flutter analyze` and `flutter test`.

## Walkthrough

1. In **Watchlist**, add stocks with the playlist icon. Use the menu to create, rename, or delete a list. Drag a stock by its handle or remove it with the × button.
2. In **Market**, watch quotes update and flash green or red on a price move.
3. Tap a watchlist row, enter a whole number of shares, and place a buy. The confirmation shows the price used for the fill. The Trade tab also exposes order history.
4. In **Holdings**, switch between P&L, symbol, and current-value sorting. Tap a holding to open its ticket and sell shares. Selling the full position removes it.
5. Restart the app to see the saved watchlists, holdings, wallet balance, and order history. Use the app-bar theme menu to preview Light or Dark, or choose System to follow the device appearance.

Trade amounts and holding cost bases are stored in integer paise. Buys add the fill cost to the position, and partial sells reduce its cost proportionally. Displayed average cost is rounded to the nearest paise.
