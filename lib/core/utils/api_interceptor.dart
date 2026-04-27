import 'package:dio/dio.dart';
import '../../data/services/storage_service.dart';

class ApiInterceptor extends Interceptor {
  final StorageService _storage;
  final void Function()? onUnauthorized;

  ApiInterceptor(this._storage, {this.onUnauthorized});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await _storage.deleteToken();
      onUnauthorized?.call();
    }
    super.onError(err, handler);
  }
}
