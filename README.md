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