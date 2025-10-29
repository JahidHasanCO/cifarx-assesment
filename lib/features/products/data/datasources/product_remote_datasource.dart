import 'package:cifarx_assesment/core/constants/api_constants.dart';
import 'package:cifarx_assesment/core/errors/exception.dart';
import 'package:cifarx_assesment/core/services/network/api_client.dart';
import 'package:cifarx_assesment/features/products/data/models/product_model.dart';
import 'package:dio/dio.dart';

abstract class ProductRemoteDataSource {
  Future<ProductListModel> getProducts({required int skip, required int limit});
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  ProductRemoteDataSourceImpl(this.client);
  final ApiClient client;

  @override
  Future<ProductListModel> getProducts({
    required int skip,
    required int limit,
  }) async {
    try {
      final response = await client.dio.get(
        ApiConstants.productsEndpoint,
        queryParameters: {'skip': skip, 'limit': limit},
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final products = (data['products'] as List)
            .map(
              (json) => ProductModel.fromJson({
                ...json as Map<String, dynamic>,
                'cachedAt': DateTime.now().toIso8601String(),
              }),
            )
            .toList();

        return ProductListModel(
          products: products,
          total: data['total'] as int,
          skip: data['skip'] as int,
          limit: data['limit'] as int,
        );
      } else if (response.statusCode == 403) {
        throw UnauthorizedException('Unauthorized access');
      } else {
        throw ServerException('Failed to load products', response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        throw UnauthorizedException('Unauthorized access');
      }
      throw ServerException(
        e.message ?? 'Unknown error occurred',
        e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }
}
