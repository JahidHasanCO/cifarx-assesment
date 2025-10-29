import 'package:cifarx_assesment/core/errors/exception.dart';
import 'package:cifarx_assesment/core/errors/failures.dart';
import 'package:cifarx_assesment/core/network/network_info.dart';
import 'package:cifarx_assesment/core/utils/extension/object.dart';
import 'package:cifarx_assesment/features/products/data/datasources/product_local_datasource.dart';
import 'package:cifarx_assesment/features/products/data/datasources/product_remote_datasource.dart';
import 'package:cifarx_assesment/features/products/domain/entities/product.dart';
import 'package:cifarx_assesment/features/products/domain/repositories/product_repository.dart';
import 'package:fpdart/fpdart.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, ProductList>> getProducts({
    required int skip,
    required int limit,
  }) async {
    final isConnected = await networkInfo.isConnected;

    try {
      if (isConnected) {
        final isCacheValid = await localDataSource.isCacheValid();
        if (isCacheValid && skip == 0) {
          try {
            final cachedProducts = await localDataSource.getCachedProducts();
            return Right(
              ProductList(
                products: cachedProducts.map((m) => m.toEntity()).toList(),
                total: cachedProducts.length,
                skip: 0,
                limit: cachedProducts.length,
              ),
            );
          } on Exception catch (e) {
            e.toString().doPrint(prefix: 'getCachedProducts', level: 3);
          }
        }

        final productListModel = await remoteDataSource.getProducts(
          skip: skip,
          limit: limit,
        );
        if (skip == 0) {
          await localDataSource.cacheProducts(productListModel.products);
        }
        return Right(productListModel.toEntity());
      } else {
        try {
          final cachedProducts = await localDataSource.getCachedProducts();
          return Right(
            ProductList(
              products: cachedProducts.map((m) => m.toEntity()).toList(),
              total: cachedProducts.length,
              skip: 0,
              limit: cachedProducts.length,
            ),
          );
        } on CacheException catch (e) {
          e.toString().doPrint(prefix: 'getCachedProducts', level: 3);
          return Left(CacheFailure(e.message));
        }
      }
    } on UnauthorizedException catch (e) {
      e.toString().doPrint(prefix: 'UnauthorizedException', level: 3);
      return Left(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      e.toString().doPrint(prefix: 'ServerException', level: 3);
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      e.toString().doPrint(prefix: 'NetworkException', level: 3);
      return Left(NetworkFailure(e.message));
    } on Exception catch (e) {
      e.toString().doPrint(prefix: 'Exception', level: 3);
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, ProductList>> refreshProducts({
    required int limit,
  }) async {
    final isConnected = await networkInfo.isConnected;
    if (!isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }
    try {
      await localDataSource.clearCache();
      final productListModel = await remoteDataSource.getProducts(
        skip: 0,
        limit: limit,
      );
      await localDataSource.cacheProducts(productListModel.products);

      return Right(productListModel.toEntity());
    } on UnauthorizedException catch (e) {
      e.toString().doPrint(prefix: 'UnauthorizedException', level: 3);
      return Left(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      e.toString().doPrint(prefix: 'ServerException', level: 3);
      return Left(ServerFailure(e.message));
    } on Exception catch (e) {
      e.toString().doPrint(prefix: 'Exception', level: 3);
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
}
