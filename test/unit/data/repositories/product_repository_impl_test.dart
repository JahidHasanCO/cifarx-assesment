import 'package:cifarx_assesment/core/errors/exception.dart';
import 'package:cifarx_assesment/core/errors/failures.dart';
import 'package:cifarx_assesment/core/network/network_info.dart';
import 'package:cifarx_assesment/features/products/data/datasources/product_local_datasource.dart';
import 'package:cifarx_assesment/features/products/data/datasources/product_remote_datasource.dart';
import 'package:cifarx_assesment/features/products/data/models/product_model.dart';
import 'package:cifarx_assesment/features/products/data/repositories/product_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}

class MockProductLocalDataSource extends Mock
    implements ProductLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late ProductRepositoryImpl repository;
  late MockProductRemoteDataSource mockRemoteDataSource;
  late MockProductLocalDataSource mockLocalDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockRemoteDataSource = MockProductRemoteDataSource();
    mockLocalDataSource = MockProductLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = ProductRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  final tProductModel = ProductModel(
    id: 1,
    title: 'Test Product',
    description: 'Test Description',
    category: 'test',
    price: 99.99,
    discountPercentage: 10,
    rating: 4.5,
    stock: 50,
    tags: ['test'],
    brand: 'Test Brand',
    sku: 'TEST123',
    thumbnail: 'https://test.com/image.jpg',
    images: ['https://test.com/image1.jpg'],
    cachedAt: DateTime.now(),
  );

  final tProductListModel = ProductListModel(
    products: [tProductModel],
    total: 1,
    skip: 0,
    limit: 10,
  );

  group('getProducts', () {
    const tSkip = 0;
    const tLimit = 10;

    test(
      'should check if the device is online',
          () async {
        // arrange
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
        when(() => mockLocalDataSource.isCacheValid())
            .thenAnswer((_) async => false);
        when(() => mockRemoteDataSource.getProducts(
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        )).thenAnswer((_) async => tProductListModel);
        when(() => mockLocalDataSource.cacheProducts(any()))
            .thenAnswer((_) async => {});

        // act
        await repository.getProducts(skip: tSkip, limit: tLimit);

        // assert
        verify(() => mockNetworkInfo.isConnected);
      },
    );

    test(
      'should return remote data when the call to remote data source is successful',
          () async {
        // arrange
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
        when(() => mockLocalDataSource.isCacheValid())
            .thenAnswer((_) async => false);
        when(() => mockRemoteDataSource.getProducts(
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        )).thenAnswer((_) async => tProductListModel);
        when(() => mockLocalDataSource.cacheProducts(any()))
            .thenAnswer((_) async => {});

        // act
        final result = await repository.getProducts(skip: tSkip, limit: tLimit);

        // assert
        verify(() => mockRemoteDataSource.getProducts(
          skip: tSkip,
          limit: tLimit,
        ));
        expect(result.isRight(), true);
        result.fold(
              (failure) => fail('Should not be a failure'),
              (productList) {
            expect(productList.products.length, 1);
            expect(productList.products.first.id, 1);
          },
        );
      },
    );

    test(
      'should cache the data locally when the call to remote data source is successful',
          () async {
        // arrange
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
        when(() => mockLocalDataSource.isCacheValid())
            .thenAnswer((_) async => false);
        when(() => mockRemoteDataSource.getProducts(
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        )).thenAnswer((_) async => tProductListModel);
        when(() => mockLocalDataSource.cacheProducts(any()))
            .thenAnswer((_) async => {});

        // act
        await repository.getProducts(skip: tSkip, limit: tLimit);

        // assert
        verify(() => mockRemoteDataSource.getProducts(
          skip: tSkip,
          limit: tLimit,
        ));
        verify(() => mockLocalDataSource.cacheProducts(
          tProductListModel.products,
        ));
      },
    );

    test(
      'should return UnauthorizedFailure when the remote call returns 403',
          () async {
        // arrange
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
        when(() => mockLocalDataSource.isCacheValid())
            .thenAnswer((_) async => false);
        when(() => mockRemoteDataSource.getProducts(
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        )).thenThrow(UnauthorizedException('Unauthorized access'));

        // act
        final result = await repository.getProducts(skip: tSkip, limit: tLimit);

        // assert
        expect(result.isLeft(), true);
        result.fold(
              (failure) {
            expect(failure, isA<UnauthorizedFailure>());
            expect(failure.message, 'Unauthorized access');
          },
              (productList) => fail('Should not be a success'),
        );
      },
    );

    test(
      'should return cached data when the device is offline',
          () async {
        // arrange
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
        when(() => mockLocalDataSource.getCachedProducts())
            .thenAnswer((_) async => [tProductModel]);

        // act
        final result = await repository.getProducts(skip: tSkip, limit: tLimit);

        // assert
        verifyZeroInteractions(mockRemoteDataSource);
        verify(() => mockLocalDataSource.getCachedProducts());
        expect(result.isRight(), true);
      },
    );

    test(
      'should return CacheFailure when there is no cached data and device is offline',
          () async {
        // arrange
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
        when(() => mockLocalDataSource.getCachedProducts())
            .thenThrow(CacheException('No cached data'));

        // act
        final result = await repository.getProducts(skip: tSkip, limit: tLimit);

        // assert
        expect(result.isLeft(), true);
        result.fold(
              (failure) {
            expect(failure, isA<CacheFailure>());
          },
              (productList) => fail('Should not be a success'),
        );
      },
    );
  });
}
