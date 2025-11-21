import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoppig_app/repositary/product_repositry.dart';
import 'package:shoppig_app/services/api_services.dart';

import '../models/product.dart';

// API provider using DummyJSON
final apiServiceProvider = Provider<ApiService>((ref) {
  const baseUrl = 'https://dummyjson.com'; // DummyJSON base
  return ApiService(baseUrl: baseUrl);
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final api = ref.watch(apiServiceProvider);
  return ProductRepository(api: api);
});

final productsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.fetchProducts(limit: 30);
});

// Product detail by id provider factory
final productDetailProvider = FutureProvider.family<Product, int>((
  ref,
  id,
) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.fetchProductDetail(id);
});

// Cart implementation (local, persisted to shared_preferences optional)
class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void add(Product p) {
    final idx = state.indexWhere((i) => i.product.id == p.id);
    if (idx >= 0) {
      state[idx].quantity += 1;
      state = [...state];
      return;
    }
    state = [...state, CartItem(product: p, quantity: 1)];
  }

  void remove(int productId) {
    state = state.where((i) => i.product.id != productId).toList();
  }

  void changeQuantity(int productId, int newQty) {
    final idx = state.indexWhere((i) => i.product.id == productId);
    if (idx >= 0) {
      if (newQty <= 0) {
        remove(productId);
        return;
      }
      state[idx].quantity = newQty;
      state = [...state];
    }
  }

  double total() {
    return state.fold(0.0, (s, item) => s + item.product.price * item.quantity);
  }

  void clear() => state = [];
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (ref) => CartNotifier(),
);
