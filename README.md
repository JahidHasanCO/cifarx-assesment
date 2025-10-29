# Clean Architecture Flutter - Products App

A Flutter application demonstrating Clean Architecture principles with pagination, offline caching, and robust error handling.
![Coverage](./coverage_badge.svg)

## 🚀 Features

- ✅ **Clean Architecture** - Separation of concerns with Domain, Data, and Presentation layers
- ✅ **Pagination** - Infinite scrolling with 10 items per page
- ✅ **Offline Caching** - Uses Hive for local database caching
- ✅ **Cache Expiry** - Re-fetches data after 2 minutes
- ✅ **Pull to Refresh** - Swipe down to reload data
- ✅ **State Management** - BLoC pattern for predictable state management
- ✅ **Error Handling** - Graceful handling of network, server, and authorization errors
- ✅ **403 Redirect** - Automatic redirect to login page on unauthorized access
- ✅ **Offline Indicator** - Visual feedback when displaying cached data
- ✅ **Functional Programming** - Using fpdart for Either type
- ✅ **Dependency Injection** - GetIt for managing dependencies
- ✅ **Testing** - Unit tests, widget tests, and integration tests

## 📡 API Used

**DummyJSON Products API**
- Base URL: `https://dummyjson.com`
- Endpoint: `/products`
- Documentation: [DummyJSON Products](https://dummyjson.com/docs/products)

## 🏗️ Architecture

The project follows **Clean Architecture** principles with three main layers:

### Domain Layer
- **Entities**: Pure Dart classes representing business objects
- **Repositories**: Abstract contracts for data operations
- **Use Cases**: Business logic encapsulated in single-responsibility classes

### Data Layer
- **Models**: Data transfer objects with JSON serialization
- **Data Sources**:
    - Remote: API calls using Dio
    - Local: Hive database for caching
- **Repository Implementations**: Concrete implementations of domain repositories

### Presentation Layer
- **BLoC**: State management using flutter_bloc
- **Pages**: UI screens
- **Widgets**: Reusable UI components


## 🛠️ Setup Instructions

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Used FVM (3.35.5)


## 🧪 Testing

### Test with coverage

```sh
fvm flutter test --coverage
```

### Unit test
```sh
fvm flutter test test/unit/data/repositories/product_repository_impl_test.dart
```

### Widget test

```sh
fvm flutter test test/widget/products_page_test.dart
```

### Integration test
```sh
fvm flutter drive \ --driver=test_driver/integration_test.dart \ --target=integration_test/app_test.dart --flavor development
```

## 📦 Key Dependencies

### Production
- `flutter_bloc: ^8.1.3` - State management
- `dio: ^5.4.0` - HTTP client
- `hive: ^2.2.3` - Local database
- `connectivity_plus: ^5.0.2` - Network connectivity
- `fpdart: ^1.1.0` - Functional programming
- `get_it: ^7.6.4` - Dependency injection
- `cached_network_image: ^3.3.0` - Image caching

### Development
- `mocktail: ^1.0.1` - Mocking for tests
- `bloc_test: ^9.1.5` - BLoC testing utilities
- `build_runner: ^2.4.6` - Code generation
- `json_serializable: ^6.7.1` - JSON serialization
- `hive_generator: ^2.0.1` - Hive adapter generation

## 🎯 Key Features Implementation
### Pagination
- Loads 10 products per page
- Infinite scroll triggers when user reaches 90% of the list
- Shows loading indicator at the bottom while fetching more data

### Caching Strategy
- First API call caches data locally using Hive
- Cache is valid for 2 minutes (configurable in `api_constants.dart`)
- When offline, app displays cached data with a visible indicator
- Pull-to-refresh clears cache and fetches fresh data

### Error Handling
- **403 Unauthorized**: Automatically redirects to login page
- **Network Errors**: Shows cached data if available, otherwise displays error
- **Server Errors**: Displays user-friendly error messages with retry option
- **Empty State**: Shows dedicated empty state UI

### State Management
All possible states are handled:
- `ProductsInitial` - Initial state
- `ProductsLoading` - Loading first page
- `ProductsLoaded` - Successfully loaded products
    - Includes `isLoadingMore` for pagination
    - Includes `isOffline` for offline indicator
    - Includes `hasReachedMax` for end of list
- `ProductsEmpty` - No products found
- `ProductsError` - Error occurred
    - Includes `isUnauthorized` for 403 handling


## 📝 Assumptions & Notes
1. **Cache Strategy**: The app uses a time-based cache expiry (2 minutes). After this duration, the app will fetch fresh data from the API even if cached data exists.

2. **Pagination**: The app implements infinite scrolling that triggers at 90% scroll position to provide a smooth user experience.

3. **Offline Behavior**: When offline, the app shows the last successfully cached data. If no cache exists, it displays an appropriate error message.

4. **403 Handling**: The mock login page is for demonstration purposes. In a real app, this would integrate with an authentication system.

5. **Image Caching**: Product images are cached using `cached_network_image` to improve performance and reduce network usage.

6. **Testing**: The integration test for 403 unauthorized uses mocking to simulate the error. In a real scenario, you would need a test API endpoint that returns 403.

## 🚧 Limitations

- The DummyJSON API doesn't actually return 403 errors, so the unauthorized flow is tested using mocks
- Image URLs from the API may occasionally be invalid or slow to load
- Cache size is not limited - in production, you might want to implement cache size management
