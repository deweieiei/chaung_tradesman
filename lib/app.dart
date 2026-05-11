import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/routes/app_router.dart';
import 'providers/auth_provider.dart';
import 'data/services/api_client.dart';

class App extends StatefulWidget {
  const App({super.key});
  @override State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AuthProvider _authProvider;

  @override
  void initState() {
    super.initState();
    ApiClient.setNavigatorKey(_navigatorKey);
    _authProvider = AuthProvider()..init();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _authProvider,
      child: Consumer<AuthProvider>(
        builder: (_, auth, __) {
          final router = AppRouter.router(auth);
          return MaterialApp.router(
            title:            'ChaungThai ช่าง',
            debugShowCheckedModeBanner: false,
            theme:            AppTheme.light,
            locale:           context.locale,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            routerConfig:     router,
          );
        },
      ),
    );
  }
}
