import 'package:flutter/material.dart';

import 'app/router/app_router.dart';
import 'app/theme/app_theme.dart';

void main() {
  runApp(const ShubexApp());
}

class ShubexApp extends StatelessWidget {
  const ShubexApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SHUBEX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      routerConfig: AppRouter.router,
    );
  }
}
