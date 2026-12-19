# 🛍️ Simple Store

A clean and modern **e-commerce product catalog** mobile app built with **Flutter**.
Browse products fetched from a real API, search and filter them, save your favorites,
and manage a shopping cart that stays with you even after closing the app.

---

## ✨ Features

- 🌐 **Live product catalog** loaded from a real REST API (DummyJSON)
- 🔍 **Instant search** by product name, category, or description
- 🏷️ **Category filtering** with horizontally scrollable chips
- 📄 **Product details** screen with image, price, and description
- ❤️ **Favorites** – add or remove products with a single tap
- 🛒 **Shopping cart** – add items, change quantities, remove items, and see the live total
- 💾 **Persistent storage** – your cart and favorites are still there after restarting the app
- 🔄 **Complete UI states** – loading indicator, error message with a **Retry** button, and empty states
- 🖼️ Graceful fallback icon when a product image fails to load

---

## 📱 Screenshots

| Home | Product Details | Cart | Favorites |
|:----:|:---------------:|:----:|:---------:|
| ![Home](screenshots/home.png) | ![Details](screenshots/details.png) | ![Cart](screenshots/cart.png) | ![Favorites](screenshots/favorites.png) |

---

## 🧰 Packages Used

| Package | Purpose |
|---------|---------|
| [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) | State management |
| [`dio`](https://pub.dev/packages/dio) | Networking (HTTP requests to the API) |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Local storage for the cart and favorites |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) | iOS-style icons |

---

## 🧠 State Management – Riverpod

The app uses **`flutter_riverpod`**. Business logic lives in providers, and the UI only
watches them and reacts to changes.

| Provider | Type | Responsibility |
|----------|------|----------------|
| `productsProvider` | `FutureProvider` | Fetches products from the API and exposes loading / error / data states |
| `cartProvider` | `StateNotifierProvider` | Holds the cart, handles add / remove / increase / decrease, and saves every change locally |
| `favoritesProvider` | `StateNotifierProvider` | Holds favorite product IDs, handles toggling, and saves every change locally |
| `cartCountProvider` | `Provider` | Derived value: total number of items in the cart (shown in the bottom bar) |

**Data flow:**

1. The UI calls `ref.read(provider.notifier).method()` to perform an action (e.g. add to cart).
2. The notifier creates a new state and saves it through `StorageService`.
3. Widgets using `ref.watch(provider)` rebuild automatically with the new state.
4. On app start, each notifier loads its saved data from `shared_preferences`.

---

## 🌐 Networking

All API calls live in a dedicated `ApiService` class built on **Dio** – widgets never
call the API directly. The data is exposed to the UI through `productsProvider`.

- **API:** [DummyJSON](https://dummyjson.com) – `GET /products`
- **Models:** `Product` and `CartItem`, with `fromJson` / `toJson`
- **States handled:** loading, error (with retry), and empty

---

## 🗂️ Project Structure

```
lib/
├── main.dart                 # App entry point and UI screens
├── models/
│   ├── product.dart          # Product model (fromJson / toJson)
│   └── cart_item.dart        # Cart item model with subtotal
├── providers/
│   ├── products_provider.dart
│   ├── cart_provider.dart
│   └── favorites_provider.dart
└── services/
    ├── api_service.dart      # Dio-based API calls
    └── storage_service.dart  # shared_preferences wrapper
```

---

## 🚀 Getting Started

**Prerequisites:** [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.

```bash
# 1. Clone the repository
git clone https://github.com/mohamednabil222/Our_collage_project.git

# 2. Go to the project folder
cd Our_collage_project

# 3. Install dependencies
flutter pub get

# 4. Run the app
flutter run
```

---

## 📦 Download APK

👉 [Download the latest release APK](https://github.com/mohamednabil222/Our_collage_project/releases)

---

## 👨‍💻 Author

**Mohamed Nabil**
College project – Mobile Application Development course.
