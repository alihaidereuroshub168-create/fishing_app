import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../models/product.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (_) => ProductRepository(ApiClient.instance),
);

/// Product source backed by the backend API.
class ProductRepository {
  const ProductRepository(this._api);

  final ApiClient _api;

  /// Default Home list: first 5 products. Filters match category and/or type.
  Future<List<Product>> filterProducts({String? category, String? type}) async {
    final dynamic data = await _api.get(
      '/api/products',
      query: {'category': ?category, 'type': ?type},
    );
    return _list(data);
  }

  Future<List<Product>> searchProducts(String query) async {
    final String q = query.trim();
    if (q.isEmpty) return const [];
    final dynamic data = await _api.get('/api/products', query: {'search': q});
    return _list(data);
  }

  Future<List<Product>> getFavorites() async {
    final dynamic data = await _api.get('/api/favorites');
    return _list(data, key: 'favorites');
  }

  Future<void> addFavorite(String productId) async {
    await _api.post('/api/favorites', body: {'productId': productId});
  }

  Future<void> removeFavorite(String productId) async {
    await _api.delete('/api/favorites/$productId');
  }

  List<Product> _list(dynamic data, {String key = 'products'}) {
    final List<dynamic> raw = (data[key] as List?) ?? const [];
    return raw.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }
}
