import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart'
    show ChangeNotifierProvider, ListenableProvider;

import 'app/data/trading_store.dart';
import 'app/router/app_router.dart';
import 'app/theme/app_theme.dart';
import 'features/market/data/datasources/mock_market_data_source.dart';
import 'features/market/domain/repositories/market_repository.dart';
import 'features/market/domain/repositories/market_repository_impl.dart';
import 'features/market/presentation/bloc/market_bloc.dart';
import 'features/market/presentation/bloc/market_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppStartup());
}

class AppStartup extends StatefulWidget {
  const AppStartup({super.key});

  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  Future<TradingStore> _load = TradingStore.open();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _load,
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: Scaffold(
            body: Center(
              child: snapshot.hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load saved trading data.'),
                        TextButton(
                          onPressed: () =>
                              setState(() => _load = TradingStore.open()),
                          child: const Text('Try again'),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        );
      }

      return ChangeNotifierProvider<TradingStore>(
        create: (_) => snapshot.requireData,
        lazy: false,
        child: RepositoryProvider<MockMarketDataSource>(
          create: (_) => MockMarketDataSource()
            ..start(
              ticksPerSecond: const int.fromEnvironment(
                'MARKET_TICKS_PER_SECOND',
                defaultValue: 1,
              ),
            ),
          dispose: (source) => source.dispose(),
          child: RepositoryProvider<MarketRepository>(
            create: (context) =>
                MarketRepositoryImpl(context.read<MockMarketDataSource>()),
            child: const ShubexApp(),
          ),
        ),
      );
    },
  );
}

class ShubexApp extends StatefulWidget {
  const ShubexApp({super.key});

  @override
  State<ShubexApp> createState() => _ShubexAppState();
}

class _ShubexAppState extends State<ShubexApp> {
  final _themeMode = ValueNotifier(ThemeMode.system);

  @override
  void dispose() {
    _themeMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ListenableProvider<ValueNotifier<ThemeMode>>.value(
        value: _themeMode,
        child: BlocProvider(
          create: (context) =>
              MarketBloc(context.read<MarketRepository>())
                ..add(const MarketStarted()),
          child: ValueListenableBuilder(
            valueListenable: _themeMode,
            builder: (context, mode, _) => MaterialApp.router(
              title: 'SHUBEX',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: mode,
              routerConfig: AppRouter.router,
            ),
          ),
        ),
      );
}
