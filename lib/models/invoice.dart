import 'package:hive/hive.dart';
import 'product.dart';

part 'invoice.g.dart';

@HiveType(typeId: 1)
class Invoice extends HiveObject {
  @HiveField(0)
  final List<Product> items;

  @HiveField(1)
  final double totalAmount;

  @HiveField(2)
  final DateTime date;

  Invoice({
    required this.items,
    required this.totalAmount,
    required this.date,
  });
}
