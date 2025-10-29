import 'package:cifarx_assesment/core/errors/failures.dart';
import 'package:cifarx_assesment/features/products/domain/entities/product.dart';
import 'package:fpdart/fpdart.dart';

abstract class ProductRepository {
  Future<Either<Failure, ProductList>> getProducts({
    required int skip,
    required int limit,
  });

  Future<Either<Failure, ProductList>> refreshProducts({required int limit});
}
