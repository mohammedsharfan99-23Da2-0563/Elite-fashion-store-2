import '../services/database_service.dart';

void main() async {
  final dbService = DatabaseService();
  final stream = dbService.getProducts();
  final products = await stream.first;
  print('Loaded ${products.length} products');
}
