import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('th'), Locale('en')],
      path:             'assets/translations',
      fallbackLocale:   const Locale('th'),
      child:            const App(),
    ),
  );
}
