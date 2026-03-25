import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/invoice.dart';
import '../services/gst_calculator.dart';
import '../services/db_service.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final DbService _dbService = DbService();
  List<Product> cart = [];

  final List<Product> _dummyProducts = [
    Product(name: 'Industrial Power Drill', price: 12450.00, gst: 18.0),
    Product(name: 'High-Precision Caliper', price: 3200.00, gst: 18.0),
    Product(name: 'Protective Gear Set', price: 850.00, gst: 5.0),
    Product(name: 'Lithium Battery Pack', price: 4100.00, gst: 18.0),
    Product(name: 'Office Chair', price: 6500.00, gst: 12.0),
  ];

  void _addDummyProduct() {
    setState(() {
      _dummyProducts.shuffle();
      cart.add(_dummyProducts.first);
    });
  }

  void _clearCart() {
    setState(() {
      cart.clear();
    });
  }

  double _calculateGrandTotal() {
    double total = 0;
    for (var product in cart) {
      total += calculateTotal(product.price, product.gst);
    }
    return total;
  }

  double _calculateTotalGst(bool isCgst) {
    double totalTax = 0;
    for (var product in cart) {
      double gstAmount = (product.price * product.gst) / 100;
      totalTax += gstAmount / 2;
    }
    return totalTax;
  }

  void _generateBill() {
    if (cart.isEmpty) return;

    final double grandTotal = _calculateGrandTotal();
    final invoice = Invoice(
      items: List.from(cart), // Create a copy of the list
      totalAmount: grandTotal,
      date: DateTime.now(),
    );

    _dbService.addInvoice(invoice);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bill generated and saved successfully!')),
    );

    setState(() {
      cart.clear();
    });

    Navigator.pushReplacementNamed(context, '/history');
  }

  @override
  Widget build(BuildContext context) {
    double grandTotal = _calculateGrandTotal();
    double totalCgst = _calculateTotalGst(true);
    double totalSgst = _calculateTotalGst(false);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Billing', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F5298))),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF4A4A4A)),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: Color(0xFF4A4A4A)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: _addDummyProduct,
                  icon: const Icon(Icons.add_shopping_cart, color: Colors.white, size: 18),
                  label: const Text('Add Product', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005CAA),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _clearCart,
                  icon: const Icon(Icons.remove_shopping_cart, color: Colors.red, size: 18),
                  label: const Text('Clear', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: cart.isEmpty
                ? const Center(
                    child: Text(
                      'Cart is empty. Add products to generate a bill.',
                      style: TextStyle(color: Color(0xFF6B7280)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final product = cart[index];
                      final itemTotal = calculateTotal(product.price, product.gst);

                      return Card(
                        color: Colors.white,
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Base: ₹${product.price.toStringAsFixed(2)} | GST: ${product.gst}%',
                                      style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${itemTotal.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF005CAA),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFF3F4F6),
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CGST', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4B5563))),
                        const SizedBox(height: 4),
                        Text('₹${totalCgst.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, color: Color(0xFF1F2937))),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SGST', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4B5563))),
                        const SizedBox(height: 4),
                        Text('₹${totalSgst.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, color: Color(0xFF1F2937))),
                      ],
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('TOTAL AMOUNT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF005CAA), letterSpacing: 1.2)),
                          const SizedBox(height: 4),
                          Text('₹${grandTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 55,
                        child: ElevatedButton(
                          onPressed: cart.isEmpty ? null : _generateBill,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005CAA),
                            disabledBackgroundColor: const Color(0xFF9CA3AF),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('GENERATE BILL', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: const Color(0xFF005CAA),
        unselectedItemColor: const Color(0xFF6B7280),
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 0) Navigator.pushReplacementNamed(context, '/');
          if (index == 2) Navigator.pushReplacementNamed(context, '/history');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'HOME'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'BILLING'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'HISTORY'),
        ],
      ),
    );
  }
}
