import 'package:cifarx_assesment/core/constants/api_constants.dart';
import 'package:cifarx_assesment/core/errors/exception.dart';
import 'package:cifarx_assesment/features/products/data/models/product_model.dart';
import 'package:hive/hive.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts();
  Future<void> cacheProducts(List<ProductModel> products);
  Future<void> clearCache();
  Future<bool> isCacheValid();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {

  ProductLocalDataSourceImpl(this.productBox);
  final Box<ProductModel> productBox;
  static const String cacheKey = 'products';
  static const String lastCacheTimeKey = 'last_cache_time';

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      final products = productBox.values.toList();
      if (products.isEmpty) {
        throw CacheException('No cached products found');
      }
      return products;
    } catch (e) {
      throw CacheException('Failed to get cached products: $e');
    }
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      await productBox.clear();
      for (var i = 0; i < products.length; i++) {
        await productBox.put(i, products[i]);
      }
      // Store the cache time in a separate box
      final metaBox = await Hive.openBox('meta');
      await metaBox.put(lastCacheTimeKey, DateTime.now().toIso8601String());
    } catch (e) {
      throw CacheException('Failed to cache products: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await productBox.clear();
    } on Exception catch (e) {
      throw CacheException('Failed to clear cache: $e');
    }
  }

  @override
  Future<bool> isCacheValid() async {
    try {
      final metaBox = await Hive.openBox('meta');
      final lastCacheTimeStr = metaBox.get(lastCacheTimeKey) as String?;

      if (lastCacheTimeStr == null) {
        return false;
      }

      final lastCacheTime = DateTime.parse(lastCacheTimeStr);
      final difference = DateTime.now().difference(lastCacheTime);

      return difference.inMinutes < ApiConstants.cacheDurationMinutes;
    } on Exception catch (e) {
      return false;
    }
  }
}