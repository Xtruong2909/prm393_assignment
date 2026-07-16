import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:project/repository/database_helper.dart';
import 'package:project/view/login_screen.dart';
import 'package:provider/provider.dart';
import 'package:project/provider/cart_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:project/view/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  try {
    await DatabaseHelper.instance.database.timeout(const Duration(seconds: 3));
  } catch (e) {
    // Database error

  }
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => CartProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beverage Manager',
      theme: buildAppTheme(),
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    );
  }
}
