import 'package:cifarx_assesment/features/products/domain/entities/product.dart';
import 'package:cifarx_assesment/features/products/presentation/bloc/products_bloc.dart';
import 'package:cifarx_assesment/features/products/presentation/bloc/products_state.dart';
import 'package:cifarx_assesment/features/products/presentation/pages/products_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductsBloc extends Mock implements ProductsBloc {}

void main() {
  late MockProductsBloc mockProductsBloc;

  setUp(() {
    mockProductsBloc = MockProductsBloc();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<ProductsBloc>.value(
        value: mockProductsBloc,
        child: const ProductsPage(),
      ),
    );
  }

  const tProduct = Product(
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
  );

  testWidgets('should show loading indicator when state is ProductsLoading', (
    WidgetTester tester,
  ) async {
    // arrange
    when(() => mockProductsBloc.state).thenReturn(const ProductsLoading());
    when(() => mockProductsBloc.stream).thenAnswer(
      (_) => Stream.fromIterable([const ProductsLoading()]),
    );

    // act
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    // assert
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('should show products list when state is ProductsLoaded', (
    WidgetTester tester,
  ) async {
    // arrange
    const productsLoadedState = ProductsLoaded(
      products: [tProduct],
    );
    when(() => mockProductsBloc.state).thenReturn(productsLoadedState);
    when(() => mockProductsBloc.stream).thenAnswer(
      (_) => Stream.fromIterable([productsLoadedState]),
    );

    // act
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // assert
    expect(find.text('Test Product'), findsOneWidget);
    expect(find.text('Test Description'), findsOneWidget);
  });

  testWidgets('should show error message when state is ProductsError', (
    WidgetTester tester,
  ) async {
    // arrange
    const errorState = ProductsError(
      message: 'Test Error',
    );
    when(() => mockProductsBloc.state).thenReturn(errorState);
    when(() => mockProductsBloc.stream).thenAnswer(
      (_) => Stream.fromIterable([errorState]),
    );

    // act
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // assert
    expect(find.text('Oops! Something went wrong'), findsOneWidget);
    expect(find.text('Test Error'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('should show offline indicator when isOffline is true', (
    WidgetTester tester,
  ) async {
    // arrange
    const productsLoadedState = ProductsLoaded(
      products: [tProduct],
      isOffline: true,
    );
    when(() => mockProductsBloc.state).thenReturn(productsLoadedState);
    when(() => mockProductsBloc.stream).thenAnswer(
      (_) => Stream.fromIterable([productsLoadedState]),
    );

    // act
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // assert
    expect(find.text('You are offline - Showing cached data'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
  });

  testWidgets('should show empty state when state is ProductsEmpty', (
    WidgetTester tester,
  ) async {
    // arrange
    when(() => mockProductsBloc.state).thenReturn(const ProductsEmpty());
    when(() => mockProductsBloc.stream).thenAnswer(
      (_) => Stream.fromIterable([const ProductsEmpty()]),
    );

    // act
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // assert
    expect(find.text('No products found'), findsOneWidget);
    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
  });
}
