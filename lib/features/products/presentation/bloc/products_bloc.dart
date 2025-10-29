import 'dart:async';

import 'package:cifarx_assesment/core/constants/api_constants.dart';
import 'package:cifarx_assesment/core/errors/failures.dart';
import 'package:cifarx_assesment/core/network/network_info.dart';
import 'package:cifarx_assesment/features/products/domain/usecases/get_products.dart';
import 'package:cifarx_assesment/features/products/domain/usecases/refresh_products.dart';
import 'package:cifarx_assesment/features/products/presentation/bloc/products_event.dart';
import 'package:cifarx_assesment/features/products/presentation/bloc/products_state.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc({
    required this.getProducts,
    required this.refreshProducts,
    required this.networkInfo,
  }) : super(const ProductsInitial()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<LoadMoreProductsEvent>(_onLoadMoreProducts);
    on<RefreshProductsEvent>(_onRefreshProducts);
    on<ConnectivityChanged>(_onConnectivityChanged);
    _subscribeToConnectivity();
  }
  final GetProducts getProducts;
  final RefreshProducts refreshProducts;
  final NetworkInfo networkInfo;
  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;

  int _currentSkip = 0;
  int _totalProducts = 0;


  void _subscribeToConnectivity() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      result,
    ) {
      add(ConnectivityChanged(result));
    });
  }

  Future<void> _onConnectivityChanged(
    ConnectivityChanged event,
    Emitter<ProductsState> emit,
  ) async {
    final isOnline =
        event.result.contains(ConnectivityResult.wifi) ||
        event.result.contains(ConnectivityResult.mobile) ||
        event.result.contains(ConnectivityResult.ethernet);

    if (state is ProductsLoaded) {
      emit((state as ProductsLoaded).copyWith(isOffline: !isOnline));
    }
  }

  Future<void> _onLoadProducts(
    LoadProductsEvent event,
    Emitter<ProductsState> emit,
  ) async {
    emit(const ProductsLoading());
    final result = await getProducts(
      GetProductsParams(
        skip: 0,
        limit: ApiConstants.pageLimit,
      ),
    );
    await result.fold(
      (failure) {
        if (failure is UnauthorizedFailure) {
          emit(
            ProductsError(message: failure.message, isUnauthorized: true),
          );
        } else {
          emit(ProductsError(message: _mapFailureToMessage(failure)));
        }
      },
      (productList) async {
        if (productList.products.isEmpty) {
          emit(const ProductsEmpty());
        } else {

          _currentSkip = productList.skip + productList.products.length;
          _totalProducts = productList.total;
          final isConnected = await networkInfo.isConnected;
          emit(
            ProductsLoaded(
              products: productList.products,
              hasReachedMax: _currentSkip >= _totalProducts,
              isOffline: !isConnected,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadMoreProducts(
    LoadMoreProductsEvent event,
    Emitter<ProductsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ProductsLoaded || currentState.hasReachedMax) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    final result = await getProducts(
      GetProductsParams(
        skip: _currentSkip,
        limit: ApiConstants.pageLimit,
      ),
    );

    result.fold(
      (failure) {
        emit(currentState.copyWith(isLoadingMore: false));
      },
      (productList) {
        _currentSkip += productList.products.length;

        emit(
          ProductsLoaded(
            products: [...currentState.products, ...productList.products],
            hasReachedMax: _currentSkip >= _totalProducts,
            isOffline: currentState.isOffline,
          ),
        );
      },
    );
  }

  Future<void> _onRefreshProducts(
    RefreshProductsEvent event,
    Emitter<ProductsState> emit,
  ) async {
    _currentSkip = 0;

    final result = await refreshProducts(
      RefreshProductsParams(
        limit: ApiConstants.pageLimit,
      ),
    );

    result.fold(
      (failure) {
        if (failure is UnauthorizedFailure) {
          emit(
            ProductsError(
              message: failure.message,
              isUnauthorized: true,
            ),
          );
        } else {
          if (state is ProductsLoaded) {
            emit((state as ProductsLoaded).copyWith());
          }
        }
      },
      (productList) {
        if (productList.products.isEmpty) {
          emit(const ProductsEmpty());
        } else {
          _currentSkip = productList.products.length;
          _totalProducts = productList.total;

          emit(
            ProductsLoaded(
              products: productList.products,
              hasReachedMax: _currentSkip >= _totalProducts,
            ),
          );
        }
      },
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case const (ServerFailure):
        return 'Server Error: ${failure.message}';
      case CacheFailure _:
        return 'Cache Error: ${failure.message}';
      case NetworkFailure _:
        return 'No Internet Connection';
      case UnauthorizedFailure _:
        return 'Unauthorized: ${failure.message}';
      default:
        return 'Something went wrong. Check your internet connection';
    }
  }

  @override
  Future<void> close() async {
    await _connectivitySubscription.cancel();
    return super.close();
  }
}
