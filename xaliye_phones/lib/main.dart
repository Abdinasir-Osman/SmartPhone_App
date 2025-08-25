import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'colors.dart';
import 'navigation/app_router.dart';
import 'context/cart_context.dart';
import 'context/settings_provider.dart';

void main() {
  runApp(const XaliyePhonesApp());
}

class XaliyePhonesApp extends StatefulWidget {
  const XaliyePhonesApp({super.key});

  @override
  State<XaliyePhonesApp> createState() => _XaliyePhonesAppState();
}

class _XaliyePhonesAppState extends State<XaliyePhonesApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartContext()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: MaterialApp(
        title: 'Xaliye Phones',
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.light,
          fontFamily: 'Segoe',
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.dark,
            foregroundColor: AppColors.light,
          ),
        ),
        home: AppRouter(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
