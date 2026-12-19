
import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'models/product.dart';
import 'models/cart_item.dart';
import 'services/storage_service.dart';

const Color primaryColor = Color(0xFF6254E7);
const Color backgroundColor = Color(0xFFF8F9FC);

void main() {
  runApp(const SimpleStoreApp());
}

// --------------------------------------------------
// MAIN APP
// --------------------------------------------------

class SimpleStoreApp extends StatefulWidget {
  const SimpleStoreApp({super.key});

  @override
  State<SimpleStoreApp> createState() => _SimpleStoreAppState();
}



class _SimpleStoreAppState extends State<SimpleStoreApp> {
  int selectedIndex = 0;
  bool isStorageLoaded = false;
  Map<int, CartItem> cart = {};
  Set<int> favorites = {};

  late Future<List<Product>> productsFuture;

  Future<void> saveCartData() async {
    await StorageService.saveCart(cart);
  }

  Future<void> saveFavoritesData() async {
    await StorageService.saveFavorites(favorites);
  }

  Future<void> loadSavedData() async {
    final savedCart = await StorageService.loadCart();
    final savedFavorites = await StorageService.loadFavorites();

    if (!mounted) return;

    setState(() {
      cart = savedCart;
      favorites = savedFavorites;
      isStorageLoaded = true;
    });
  }

  @override
  void initState() {
    super.initState();

    productsFuture = ApiService.getProducts();

    loadSavedData();
  }

  void retryLoadingProducts() {
    setState(() {
      productsFuture = ApiService.getProducts();
    });
  }

  int get cartCount {
    return cart.values.fold(
      0,
          (total, item) => total + item.quantity,
    );
  }

  double get cartTotal {
    return cart.values.fold(
      0,
          (total, item) => total + item.subtotal,
    );
  }

  void addToCart(Product product) {
    setState(() {
      if (cart.containsKey(product.id)) {
        final oldItem = cart[product.id]!;

        cart[product.id] = oldItem.copyWith(
          quantity: oldItem.quantity + 1,
        );
      } else {
        cart[product.id] = CartItem(
          product: product,
          quantity: 1,
        );
      }
    });
    saveCartData();
  }

  void increaseQuantity(int productId) {
    setState(() {
      final item = cart[productId];

      if (item != null) {
        cart[productId] = item.copyWith(
          quantity: item.quantity + 1,
        );
      }
    });
    saveCartData();
  }

  void decreaseQuantity(int productId) {
    setState(() {
      final item = cart[productId];

      if (item == null) return;

      if (item.quantity > 1) {
        cart[productId] = item.copyWith(
          quantity: item.quantity - 1,
        );
      } else {
        cart.remove(productId);
      }
    });
    saveCartData();
  }

  void removeFromCart(int productId) {
    setState(() {
      cart.remove(productId);
    });
    saveCartData();
  }

  void toggleFavorite(Product product) {
    setState(() {
      if (favorites.contains(product.id)) {
        favorites.remove(product.id);
      } else {
        favorites.add(product.id);
      }
    });
    saveFavoritesData();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Simple Store',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: Scaffold(
        body: FutureBuilder<List<Product>>(

          future: productsFuture,
          builder: (context, snapshot) {
            // Loading state
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: primaryColor,
                    ),
                    SizedBox(height: 15),
                    Text('Loading products...'),
                  ],
                ),
              );
            }

            // Error state
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off,
                        size: 65,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Something went wrong!',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Please check your internet connection and try again.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: retryLoadingProducts,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Empty state
            final apiProducts = snapshot.data ?? [];

            if (apiProducts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 65,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 12),
                    const Text('No products available.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: retryLoadingProducts,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              );
            }

            if (!isStorageLoaded) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Success state
            final pages = [
              StoreHomePage(
                productList: apiProducts,
                favorites: favorites,
                onToggleFavorite: toggleFavorite,
                onAddToCart: addToCart,
              ),
              CartPage(
                cart: cart,
                onIncrease: increaseQuantity,
                onDecrease: decreaseQuantity,
                onRemove: removeFromCart,
              ),
              FavoritesPage(
                favoriteProducts: apiProducts
                    .where(
                      (product) =>
                      favorites.contains(product.id),
                )
                    .toList(),
                favorites: favorites,
                onToggleFavorite: toggleFavorite,
                onAddToCart: addToCart,
              ),
              const ProfilePage(),
            ];

            return IndexedStack(
              index: selectedIndex,
              children: pages,
            );
          },
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.shopping_cart_outlined),
              activeIcon: const Icon(Icons.shopping_cart),
              label: 'Cart ($cartCount)',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              activeIcon: Icon(Icons.favorite),
              label: 'Favorites',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// HOME PAGE
// --------------------------------------------------


class StoreHomePage extends StatefulWidget {
  final Set<int> favorites;
  final Function(Product) onToggleFavorite;
  final Function(Product) onAddToCart;
  final List<Product> productList;

  const StoreHomePage({
    super.key,
    required this.productList,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  State<StoreHomePage> createState() => _StoreHomePageState();
}

class _StoreHomePageState extends State<StoreHomePage> {
  // Search controller
  final TextEditingController searchController =
  TextEditingController();

  String searchQuery = '';
  String selectedCategory = 'All';

  List<String> get categories {
    final apiCategories = widget.productList
        .map((product) => product.category)
        .toSet()
        .toList();

    apiCategories.sort();

    return ['All', ...apiCategories];
  }

  // Filter products by search and category
  List<Product> get filteredProducts {
    return widget.productList.where((product) {
      final query = searchQuery.trim().toLowerCase();

      final matchesSearch =
          product.name.toLowerCase().contains(query) ||
              product.category.toLowerCase().contains(query) ||
              product.description.toLowerCase().contains(query);

      final matchesCategory =
          selectedCategory == 'All' ||
              product.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  // Clear search
  void clearSearch() {
    searchController.clear();

    setState(() {
      searchQuery = '';
    });
  }

  // Open product details
  void openProductDetails(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsPage(
          product: product,
          isFavorite: widget.favorites.contains(product.id),
          onToggleFavorite: () {
            widget.onToggleFavorite(product);
            setState(() {});
          },
          onAddToCart: () {
            widget.onAddToCart(product);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${product.name} added to cart'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedProducts = filteredProducts;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, Welcome 👋',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Simple Store',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor:
                    primaryColor.withOpacity(0.1),
                    child: IconButton(
                      icon: const Icon(
                        Icons.shopping_bag_outlined,
                        color: primaryColor,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Open the Cart tab below to view your cart.',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Search field
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: clearSearch,
                  )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
            ),
          ),

          // Categories title
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 10),
              child: Text(
                'Categories',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Category filters
          SliverToBoxAdapter(
            child: SizedBox(
              height: 42,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) =>
                const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected =
                      selectedCategory == category;

                  return ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    selectedColor: primaryColor,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Colors.black,
                    ),
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  );
                },
              ),
            ),
          ),

          // Results title and count
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Popular Products',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${displayedProducts.length} products',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // No results message
          if (displayedProducts.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 45,
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.search_off,
                      size: 65,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'No products found',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Try another search or category.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          selectedCategory = 'All';
                        });
                        clearSearch();
                      },
                      child: const Text('Clear Filters'),
                    ),
                  ],
                ),
              ),
            )
          else
          // Products grid
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final product = displayedProducts[index];

                    return ProductCard(
                      product: product,
                      isFavorite:
                      widget.favorites.contains(product.id),
                      onTap: () =>
                          openProductDetails(product),
                      onFavorite: () {
                        widget.onToggleFavorite(product);
                        setState(() {});
                      },
                      onAddToCart: () {
                        widget.onAddToCart(product);

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          SnackBar(
                            content: Text(
                              '${product.name} added to cart',
                            ),
                          ),
                        );
                      },
                    );
                  },
                  childCount: displayedProducts.length,
                ),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
              ),
            ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 20),
          ),
        ],
      ),
    );
  }
}


// --------------------------------------------------
// PRODUCT CARD
// --------------------------------------------------

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    product.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return const Center(
                        child: Icon(Icons.image_not_supported),
                      );
                    },
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 17,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 19,
                        onPressed: onFavorite,
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Spacer(),
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.category,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: primaryColor,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            iconSize: 17,
                            onPressed: onAddToCart,
                            icon: const Icon(
                              Icons.shopping_cart_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// PRODUCT DETAILS PAGE
// --------------------------------------------------

class ProductDetailsPage extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToCart;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            onPressed: onToggleFavorite,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.black,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 320,
              width: double.infinity,
              child: Image.network(
                product.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return const Center(
                    child: Icon(Icons.image_not_supported, size: 60),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category,
                    style: const TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: const TextStyle(
                      color: Colors.grey,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: onAddToCart,
                      icon: const Icon(Icons.shopping_cart),
                      label: const Text('Add to Cart'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// CART PAGE
// --------------------------------------------------

class CartPage extends StatelessWidget {
  final Map<int, CartItem> cart;
  final Function(int) onIncrease;
  final Function(int) onDecrease;
  final Function(int) onRemove;

  const CartPage({
    super.key,
    required this.cart,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  double get total {
    return cart.values.fold(
      0,
          (sum, item) => sum + item.subtotal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = cart.values.toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Cart',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            if (items.isEmpty)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 75,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Your cart is empty',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final product = item.product;

                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              product.image,
                              width: 85,
                              height: 90,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                return const SizedBox(
                                  width: 85,
                                  height: 90,
                                  child: Icon(Icons.image_not_supported),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '\$${product.price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _QuantityButton(
                                      icon: Icons.remove,
                                      onTap: () =>
                                          onDecrease(product.id),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    _QuantityButton(
                                      icon: Icons.add,
                                      onTap: () =>
                                          onIncrease(product.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => onRemove(product.id),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Checkout will be added in a future stage.',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Continue'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// QUANTITY BUTTON
// --------------------------------------------------

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QuantityButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 17,
          color: primaryColor,
        ),
      ),
    );
  }
}

// --------------------------------------------------
// FAVORITES PAGE
// --------------------------------------------------

class FavoritesPage extends StatelessWidget {
  final List<Product> favoriteProducts;
  final Set<int> favorites;
  final Function(Product) onToggleFavorite;
  final Function(Product) onAddToCart;

  const FavoritesPage({
    super.key,
    required this.favoriteProducts,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Favorites',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            if (favoriteProducts.isEmpty)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 75,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No favorite products yet',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: GridView.builder(
                  itemCount: favoriteProducts.length,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (context, index) {
                    final product = favoriteProducts[index];

                    return ProductCard(
                      product: product,
                      isFavorite: favorites.contains(product.id),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailsPage(
                              product: product,
                              isFavorite:
                              favorites.contains(product.id),
                              onToggleFavorite: () =>
                                  onToggleFavorite(product),
                              onAddToCart: () {
                                onAddToCart(product);
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${product.name} added to cart',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                      onFavorite: () =>
                          onToggleFavorite(product),
                      onAddToCart: () {
                        onAddToCart(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${product.name} added to cart',
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// PROFILE PAGE
// --------------------------------------------------

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Profile',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            const Center(
              child: CircleAvatar(
                radius: 45,
                backgroundColor: Color(0xFFE9E6FF),
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 15),
            const Center(
              child: Text(
                'Store User',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 30),
            _ProfileOption(
              icon: Icons.person_outline,
              title: 'Personal Information',
            ),
            _ProfileOption(
              icon: Icons.location_on_outlined,
              title: 'My Addresses',
            ),
            _ProfileOption(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
            ),
            _ProfileOption(
              icon: Icons.settings_outlined,
              title: 'Settings',
            ),
            _ProfileOption(
              icon: Icons.help_outline,
              title: 'Help & Support',
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// PROFILE OPTION
// --------------------------------------------------

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;

  const _ProfileOption({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: primaryColor,
      ),
      title: Text(title),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$title will be available later.'),
          ),
        );
      },
    );
  }
}
