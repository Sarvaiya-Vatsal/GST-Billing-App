import 'package:hive/hive.dart';
import '../models/product.dart';
import '../models/invoice.dart';


class DbService {
  final Box<Product> _box = Hive.box<Product>('products');

  void addProduct(Product product) {
    _box.add(product);
  }

  List<Product> getProducts() {
    return _box.values.toList();
  }

  void deleteProduct(int index) {
    _box.deleteAt(index);
  }

  // Invoice methods
  final Box<Invoice> _invoiceBox = Hive.box<Invoice>('invoices');

  void addInvoice(Invoice invoice) {
    _invoiceBox.add(invoice);
  }

  List<Invoice> getInvoices() {
    return _invoiceBox.values.toList();
  }
}

