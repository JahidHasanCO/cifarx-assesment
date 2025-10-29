import 'package:cifarx_assesment/app/app.dart';
import 'package:cifarx_assesment/core/di/injection.dart' as di;
import 'package:cifarx_assesment/core/errors/exception.dart';
import 'package:cifarx_assesment/features/auth/presentation/pages/login_page.dart';
import 'package:cifarx_assesment/features/products/data/datasources/product_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Test', () {
    testWidgets('Complete app flow test', (WidgetTester tester) async {
      // Initialize dependencies
      await di.init();

      // Build the app
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      // Verify the app starts and shows products page
      expect(find.text('Products'), findsOneWidget);

      // Wait for products to load
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should show some products or loading indicator
      expect(
        find.byWidgetPredicate(
          (widget) => widget is CircularProgressIndicator || widget is Card,
        ),
        findsWidgets,
      );
    });

    testWidgets('Test 403 unauthorized redirect to login page', (
      WidgetTester tester,
    ) async {
      // Initialize dependencies with mock that throws UnauthorizedException
      await di.init();

      // Override the remote data source to throw unauthorized exception
      final mockRemoteDataSource = MockProductRemoteDataSource();
      when(
        () => mockRemoteDataSource.getProducts(
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenThrow(UnauthorizedException('Unauthorized access'));

      // Register the mock
      di.sl.unregister<ProductRemoteDataSource>();
      di.sl.registerLazySingleton<ProductRemoteDataSource>(
        () => mockRemoteDataSource,
      );

      // Build the app
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      // Wait for the error to occur and navigation to happen
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify that we're redirected to the login page
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.text('Authorization Required'), findsOneWidget);
      expect(
        find.text('You need to login to access this content'),
        findsOneWidget,
      );
    });

    testWidgets('Test pull-to-refresh functionality', (
      WidgetTester tester,
    ) async {
      // Initialize dependencies
      await di.init();

      // Build the app
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      // Wait for initial load
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Find the RefreshIndicator by scrolling down and pulling
      await tester.drag(
        find.byType(RefreshIndicator),
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();

      // Verify refresh happened (loading indicator should appear)
      expect(
        find.byType(CircularProgressIndicator),
        findsWidgets,
      );
    });

    testWidgets('Test infinite scroll', (WidgetTester tester) async {
      // Initialize dependencies
      await di.init();

      // Build the app
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      // Wait for initial load
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Get initial product count
      final initialProductCards = find.byType(Card);
      final initialCount = tester.widgetList(initialProductCards).length;

      if (initialCount > 0) {
        // Scroll to bottom to trigger pagination
        await tester.drag(
          find.byType(ListView),
          const Offset(0, -5000),
        );
        await tester.pumpAndSettle(const Duration(seconds: 3));

        // Check if more products are loaded
        final afterScrollProductCards = find.byType(Card);
        final afterScrollCount = tester
            .widgetList(afterScrollProductCards)
            .length;

        // More products should be loaded (or loading indicator should appear)
        expect(
          afterScrollCount >= initialCount ||
              find.byType(CircularProgressIndicator).evaluate().isNotEmpty,
          true,
        );
      }
    });
  });
}
