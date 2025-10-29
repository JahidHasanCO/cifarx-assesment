import 'package:cifarx_assesment/app/app.dart';
import 'package:cifarx_assesment/core/di/injection.dart' as di;
import 'package:cifarx_assesment/core/errors/exception.dart';
import 'package:cifarx_assesment/features/auth/presentation/pages/login_page.dart';
import 'package:cifarx_assesment/features/products/data/datasources/product_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}


void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();

    // Mock platform channels
    const MethodChannel('plugins.flutter.io/path_provider')
        .setMockMethodCallHandler((MethodCall methodCall) async {
      if (methodCall.method == 'getApplicationDocumentsDirectory') {
        return '/fake/path';
      }
      return null;
    });

    await Hive.close();
    Hive.resetAdapters();

    // Initialize dependencies
    await di.init();
  });



  group('End-to-End Test', () {
    testWidgets('Test 403 unauthorized redirect to login page', (
      WidgetTester tester,
    ) async {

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
  });
}
