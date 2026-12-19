
import 'package:dio/dio.dart';

import '../models/product.dart';

class ApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
      },
    ),
  );

  static Future<List<Product>> getProducts() async {
    try {
      final response = await _dio.get(
        '/products',
        queryParameters: {
          'limit': 0,
        },
      );

      final data = response.data as Map<String, dynamic>;

      final List<dynamic> productsJson = data['products'];

      return productsJson.map((item) {
        return Product.fromJson(
          item as Map<String, dynamic>,
        );
      }).toList();
    } on DioException catch (e) {
      throw Exception(
        e.message ?? 'Failed to connect to the server.',
      );
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }
}
