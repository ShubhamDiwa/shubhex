
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shubex/features/holdings/presentation/pages/holding_page.dart';

import '../shell/main_shell.dart';
import 'app_routes.dart';

import '../../features/watchlist/presentation/pages/watchlist_page.dart';
import '../../features/market/presentation/pages/market_page.dart';
import '../../features/trading/presentation/pages/trade_page.dart';

class AppRouter {
  AppRouter._();

  static const String watchlist = '/watchlist';
  static const String market = '/market';
  static const String trade = '/trade';
  static const String holdings = '/holdings';

  static final rootNavigatorKey =
  GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: rootNavigatorKey,

    initialLocation: AppRoutes.watchlist,

    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(
            navigationShell: navigationShell,
          );
        },

        branches: [
          // Branch 0 - Watchlist
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.watchlist,
                builder: (context, state) {
                  return const WatchlistPage();
                },
              ),
            ],
          ),

          // Branch 1 - Market
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.market,
                builder: (context, state) {
                  return const MarketPage();
                },
              ),
            ],
          ),

          // Branch 2 - Trade
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.trade,
                builder: (context, state) {
                  return const TradePage();
                },
              ),
            ],
          ),

          // Branch 3 - Holdings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.holdings,
                builder: (context, state) {
                  return const HoldingsPage();
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
