
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../services/storage_service.dart';
import 'products_provider.dart';

class FavoritesNotifier extends StateNotifier<Set<int>> {
  FavoritesNotifier() : super({}) {
    loadFavorites();
  }

  // Load saved favorites
  Future<void> loadFavorites() async {
    final savedFavorites = await StorageService.loadFavorites();
    state = savedFavorites;
  }

  // Toggle favorite
  void toggleFavorite(int productId) {
    final updatedFavorites = Set<int>.from(state);

    if (updatedFavorites.contains(productId)) {
      updatedFavorites.remove(productId);
    } else {
      updatedFavorites.add(productId);
    }

    state = updatedFavorites;
    StorageService.saveFavorites(state);
  }

  // Check favorite status
  bool isFavorite(int productId) {
    return state.contains(productId);
  }
}

// Favorites Provider
final favoritesProvider =
StateNotifierProvider<FavoritesNotifier, Set<int>>((ref) {
  return FavoritesNotifier();
});

// Get favorite products
final favoriteProductsProvider = Provider<List<Product>>((ref) {
  final favoriteIds = ref.watch(favoritesProvider);
  final productsAsync = ref.watch(productsProvider);

  return productsAsync.maybeWhen(
    data: (products) => products
        .where((product) => favoriteIds.contains(product.id))
        .toList(),
    orElse: () => [],
  );
});
