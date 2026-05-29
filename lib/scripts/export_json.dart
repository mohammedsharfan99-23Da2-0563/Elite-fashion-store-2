import 'dart:convert';
import 'dart:io';
import '../services/database_service.dart';

void main() async {
  final dbService = DatabaseService();
  final p = await dbService.getProducts().first;
  File('products.json').writeAsStringSync(jsonEncode(p.map((e) => e.toMap()).toList()));
  print('Exported \${p.length} products');
}
