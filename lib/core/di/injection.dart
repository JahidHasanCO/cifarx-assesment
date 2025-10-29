import 'package:cifarx_assesment/core/network/network_info.dart';
import 'package:cifarx_assesment/core/services/network/api_client.dart';
import 'package:cifarx_assesment/features/products/data/datasources/product_local_datasource.dart';
import 'package:cifarx_assesment/features/products/data/datasources/product_remote_datasource.dart';
import 'package:cifarx_assesment/features/products/data/models/product_model.dart';
import 'package:cifarx_assesment/features/products/data/repositories/product_repository_impl.dart';
import 'package:cifarx_assesment/features/products/domain/repositories/product_repository.dart';
import 'package:cifarx_assesment/features/products/domain/usecases/get_products.dart';
import 'package:cifarx_assesment/features/products/domain/usecases/refresh_products.dart';
import 'package:cifarx_assesment/features/products/presentation/bloc/products_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  await Hive.initFlutter();
  Hive.registerAdapter(ProductModelAdapter());
  final productBox = await Hive.openBox<ProductModel>('products');

  sl
    ..registerLazySingleton<ApiClient>(ApiClient.new)
    //! Core
    ..registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()))
    //! External
    ..registerLazySingleton(Connectivity.new)

    // Bloc
    ..registerFactory(
      () => ProductsBloc(
        getProducts: sl(),
        refreshProducts: sl(),
        networkInfo: sl(),
      ),
    )
    // Use cases
    ..registerLazySingleton(() => GetProducts(sl()))
    ..registerLazySingleton(() => RefreshProducts(sl()))
    // Repository
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource: sl(),
        networkInfo: sl(),
      ),
    )
    // Data sources
    ..registerLazySingleton<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<ProductLocalDataSource>(
      () => ProductLocalDataSourceImpl(productBox),
    );
}
