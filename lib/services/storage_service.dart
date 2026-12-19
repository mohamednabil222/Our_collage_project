import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../models/cart_item.dart';

class StorageService {
  static const String _cartKey = 'saved_cart';
  static const String _favoritesKey = 'saved_favorites';

  // حفظ السلة
  static Future<void> saveCart(Map<int, CartItem> cart) async {
    final prefs = await SharedPreferences.getInstance();

    final cartData = cart.values.map((item) {
      return {
        'product': item.product.toJson(),
        'quantity': item.quantity,
      };
    }).toList();

    await prefs.setString(_cartKey, jsonEncode(cartData));
  }

  // استرجاع السلة
  static Future<Map<int, CartItem>> loadCart() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(_cartKey);

    if (savedData == null) {
      return {};
    }

    try {
      final List<dynamic> decodedData = jsonDecode(savedData);

      final Map<int, CartItem> cart = {};

      for (final item in decodedData) {
        final productJson =
        Map<String, dynamic>.from(item['product']);

        final product = Product.fromJson(productJson);

        final quantity = item['quantity'] as int;

        cart[product.id] = CartItem(
          product: product,
          quantity: quantity,
        );
      }

      return cart;
    } catch (e) {
      return {};
    }
  }

  // حفظ المفضلة
  static Future<void> saveFavorites(Set<int> favorites) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _favoritesKey,
      jsonEncode(favorites.toList()),
    );
  }

  // استرجاع المفضلة
  static Future<Set<int>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(_favoritesKey);

    if (savedData == null) {
      return {};
    }

    try {
      final List<dynamic> decodedData = jsonDecode(savedData);

      return decodedData.map((id) => id as int).toSet();
    } catch (e) {
      return {};
    }
  }

  // مسح البيانات المحفوظة (للاستخدام عند الحاجة)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_cartKey);
    await prefs.remove(_favoritesKey);
  }
}