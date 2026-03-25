import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/add_product_screen.dart';
import 'screens/billing_screen.dart';
import 'screens/history_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GST Billing App',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/add_product': (context) => const AddProductScreen(),
        '/billing': (context) => const BillingScreen(),
        '/history': (context) => const HistoryScreen(),
      },
    );
  }
}
