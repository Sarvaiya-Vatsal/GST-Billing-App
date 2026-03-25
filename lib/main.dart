import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/product.dart';
import 'models/invoice.dart';

import 'screens/home_screen.dart';
import 'screens/add_product_screen.dart';
import 'screens/billing_screen.dart';
import 'screens/history_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(InvoiceAdapter());
  await Hive.openBox<Product>('products');
  await Hive.openBox<Invoice>('invoices');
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
