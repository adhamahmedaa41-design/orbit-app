import 'package:dio/dio.dart';
import '../../core/config/api_config.dart';
import '../../core/utils/api_interceptor.dart';
import 'storage_service.dart';

class ApiService {
  late final Dio dio;
  final StorageService storage;
  void Function()? onUnauthorized;

  ApiService({required this.storage, this.onUnauthorized}) {
    dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(ApiInterceptor(storage, onUnauthorized: onUnauthorized));
  }

  Future<Response> get(String path) => dio.get(path);
  Future<Response> post(String path, {Map<String, dynamic>? data}) => dio.post(path, data: data);
  Future<Response> put(String path, {Map<String, dynamic>? data}) => dio.put(path, data: data);
  Future<Response> delete(String path) => dio.delete(path);
}
