
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../services/api_service.dart';

// Fetch products from the API
final productsProvider = FutureProvider<List<Product>>((ref) async {
  return await ApiService.getProducts();
});
