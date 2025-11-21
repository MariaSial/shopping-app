import 'package:shoppig_app/services/api_services.dart';
import '../models/product.dart';

class ProductRepository {
  final ApiService api;

  ProductRepository({required this.api});

  /// Fetch products list (DummyJSON returns { products: [...], total, skip, limit })
  Future<List<Product>> fetchProducts({int limit = 20, int skip = 0}) async {
    final res = await api.get(
      '/products',
      queryParameters: {'limit': limit, 'skip': skip},
    );
    final data = res.data;
    final list = data is Map && data['products'] is List
        ? data['products'] as List
        : (data as List);
    return list
        .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Fetch single product by id: /products/{id}
  Future<Product> fetchProductDetail(int id) async {
    final res = await api.get('/products/$id');
    final data = res.data;
    return Product.fromJson(Map<String, dynamic>.from(data));
  }

  /// Optional: search
  Future<List<Product>> search(String query, {int limit = 30}) async {
    final res = await api.get(
      '/products/search',
      queryParameters: {'q': query, 'limit': limit},
    );
    final list = res.data['products'] as List;
    return list
        .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
