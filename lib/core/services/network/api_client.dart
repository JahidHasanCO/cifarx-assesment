import 'package:cifarx_assesment/core/constants/api_constants.dart';
import 'package:cifarx_assesment/core/services/network/app_interceptors.dart';
import 'package:dio/dio.dart';


class ApiClient {
  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    dio.interceptors.add(AppInterceptors(dio));
  }

  late final Dio dio;
}
