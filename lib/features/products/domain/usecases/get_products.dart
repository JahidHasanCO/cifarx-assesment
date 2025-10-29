import 'package:cifarx_assesment/core/errors/failures.dart';
import 'package:cifarx_assesment/core/usecase/usecase.dart';
import 'package:cifarx_assesment/features/products/domain/entities/product.dart';
import 'package:cifarx_assesment/features/products/domain/repositories/product_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetProducts implements UseCase<ProductList, GetProductsParams> {
  GetProducts(this.repository);
  final ProductRepository repository;

  @override
  Future<Either<Failure, ProductList>> call(GetProductsParams params) async {
    return repository.getProducts(skip: params.skip, limit: params.limit);
  }
}

class GetProductsParams {
  GetProductsParams({required this.skip, required this.limit});
  final int skip;
  final int limit;
}
