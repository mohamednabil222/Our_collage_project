
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

class CartNotifier extends StateNotifier<Map<int, CartItem>> {
  CartNotifier() : super({}) {
    loadCart();
  }

  // Load saved cart
  Future<void> loadCart() async {
    final savedCart = await StorageService.loadCart();
    state = savedCart;
  }

  // Add product to cart
  void addToCart(Product product) {
    final updatedCart = Map<int, CartItem>.from(state);

    if (updatedCart.containsKey(product.id)) {
      final currentItem = updatedCart[product.id]!;

      updatedCart[product.id] = currentItem.copyWith(
        quantity: currentItem.quantity + 1,
      );
    } else {
      updatedCart[product.id] = CartItem(
        product: product,
        quantity: 1,
      );
    }

    state = updatedCart;
    StorageService.saveCart(state);
  }

  // Remove product from cart
  void removeFromCart(int productId) {
    final updatedCart = Map<int, CartItem>.from(state);

    updatedCart.remove(productId);

    state = updatedCart;
    StorageService.saveCart(state);
  }

  // Increase quantity
  void increaseQuantity(int productId) {
    final item = state[productId];

    if (item == null) return;

    final updatedCart = Map<int, CartItem>.from(state);

    updatedCart[productId] = item.copyWith(
      quantity: item.quantity + 1,
    );

    state = updatedCart;
    StorageService.saveCart(state);
  }

  // Decrease quantity
  void decreaseQuantity(int productId) {
    final item = state[productId];

    if (item == null) return;

    if (item.quantity <= 1) {
      removeFromCart(productId);
      return;
    }

    final updatedCart = Map<int, CartItem>.from(state);

    updatedCart[productId] = item.copyWith(
      quantity: item.quantity - 1,
    );

    state = updatedCart;
    StorageService.saveCart(state);
  }

  // Clear cart
  void clearCart() {
    state = {};
    StorageService.saveCart(state);
  }
}

// Cart Provider
final cartProvider =
StateNotifierProvider<CartNotifier, Map<int, CartItem>>((ref) {
  return CartNotifier();
});

// Calculate total price
final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);

  double total = 0;

  for (final item in cart.values) {
    total += item.subtotal;
  }

  return total;
});

// Calculate total quantity
final cartCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);

  return cart.values.fold(
    0,
        (total, item) => total + item.quantity,
  );
});
