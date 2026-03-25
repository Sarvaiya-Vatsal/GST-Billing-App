import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/db_service.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final DbService _dbService = DbService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  
  // A simple dropdown state for GST, starting with 18%
  double _gstRate = 18.0;
  
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() {
    setState(() {
      _products = _dbService.getProducts();
    });
  }

  void _saveProduct() {
    final name = _nameController.text.trim();
    final priceText = _priceController.text.trim();
    
    if (name.isEmpty || priceText.isEmpty) return;
    
    final price = double.tryParse(priceText);
    if (price == null) return;

    final newProduct = Product(name: name, price: price, gst: _gstRate);
    _dbService.addProduct(newProduct);
    
    _nameController.clear();
    _priceController.clear();
    setState(() {
      _gstRate = 18.0;
    });
    
    _loadProducts();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Product added successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Add Product', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F5298))),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A4A4A)),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Container(
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: Color(0xFF005CAA), width: 3)),
              ),
              padding: const EdgeInsets.only(left: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Product Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E1E1E))),
                  SizedBox(height: 5),
                  Text('Enter the specific information for your new inventory item.', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildLabel('PRODUCT NAME'),
            _buildTextField('e.g. Wireless Mouse M350', _nameController, TextInputType.text),
            const SizedBox(height: 20),
            _buildLabel('PRICE (NUMERIC)'),
            _buildTextField('₹ 0.00', _priceController, const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 20),
            _buildLabel('GST RATE'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<double>(
                  value: _gstRate,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF6B7280)),
                  items: [0.0, 5.0, 12.0, 18.0, 28.0].map((double value) {
                    return DropdownMenuItem<double>(
                      value: value,
                      child: Text('${value.toInt()}%', style: const TextStyle(fontSize: 16, color: Color(0xFF1F2937))),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      if (newValue != null) _gstRate = newValue;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.info, color: Color(0xFF005CAA), size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'The price entered should be the base price excluding taxes. The total amount will be calculated automatically based on the selected GST rate during billing.',
                      style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saveProduct,
                icon: const Icon(Icons.save, color: Colors.white),
                label: const Text('Save Product', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF005CAA),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 10),
            const Text(
              'Saved Products',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E1E1E)),
            ),
            const SizedBox(height: 10),
            _products.isEmpty 
              ? const Text('No products saved yet.', style: TextStyle(color: Color(0xFF6B7280)))
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final product = _products[index];
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Price: ₹${product.price} | GST: ${product.gst}%'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            _dbService.deleteProduct(index);
                            _loadProducts();
                          },
                        ),
                      ),
                    );
                  },
              )
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4B5563), letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller, TextInputType type) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
