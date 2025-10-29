import 'package:cifarx_assesment/core/errors/failures.dart';
import 'package:cifarx_assesment/core/usecase/usecase.dart';
import 'package:cifarx_assesment/features/products/domain/entities/product.dart';
import 'package:cifarx_assesment/features/products/domain/repositories/product_repository.dart';
import 'package:fpdart/fpdart.dart';

class RefreshProducts implements UseCase<ProductList, RefreshProductsParams> {
  RefreshProducts(this.repository);
  final ProductRepository repository;

  @override
  Future<Either<Failure, ProductList>> call(
    RefreshProductsParams params,
  ) async {
    return repository.refreshProducts(limit: params.limit);
  }
}

class RefreshProductsParams {
  RefreshProductsParams({required this.limit});
  final int limit;
}
