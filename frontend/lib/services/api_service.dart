import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final _storage = const FlutterSecureStorage();
  late final Dio _dio = _buildDio();

  Dio _buildDio() {
    final dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    // Auth interceptor — attach JWT to every request
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: AppConstants.tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expired — trigger logout
          _storage.delete(key: AppConstants.tokenKey);
        }
        handler.next(error);
      },
    ));

    return dio;
  }

  // ─── Auth ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final response = await _dio.post('/auth/register', data: {
      'name': name, 'email': email, 'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email, 'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await _dio.get('/auth/me');
    return response.data;
  }

  // ─── Items ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getItems({
    String? search,
    String? category,
    String? status,
    String? room,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dio.get('/items', queryParameters: {
      if (search != null) 'search': search,
      if (category != null) 'category': category,
      if (status != null) 'status': status,
      if (room != null) 'room': room,
      'page': page,
      'limit': limit,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getItem(String id) async {
    final response = await _dio.get('/items/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> createItem(Map<String, dynamic> data) async {
    final response = await _dio.post('/items', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateItem(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/items/$id', data: data);
    return response.data;
  }

  Future<void> deleteItem(String id) async {
    await _dio.delete('/items/$id');
  }

  // ─── Warranties ───────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getWarranties() async {
    final response = await _dio.get('/warranties');
    return response.data;
  }

  Future<Map<String, dynamic>> createWarranty(Map<String, dynamic> data) async {
    final response = await _dio.post('/warranties', data: data);
    return response.data;
  }

  // ─── Analytics ────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getDashboardAnalytics() async {
    final response = await _dio.get('/analytics/dashboard');
    return response.data;
  }

  // ─── Rooms ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getRooms() async {
    final response = await _dio.get('/rooms');
    return response.data;
  }

  Future<Map<String, dynamic>> createRoom(Map<String, dynamic> data) async {
    final response = await _dio.post('/rooms', data: data);
    return response.data;
  }

  // ─── Maintenance ──────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getMaintenanceTasks() async {
    final response = await _dio.get('/maintenance');
    return response.data;
  }

  // ─── File Upload ──────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> uploadFile(String filePath, {String fieldName = 'file'}) async {
    final formData = FormData.fromMap({
      fieldName: await MultipartFile.fromFile(filePath),
    });
    final response = await _dio.post('/upload/single', data: formData);
    return response.data;
  }

  // ─── AI ───────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> scanReceipt(String imagePath) async {
    final formData = FormData.fromMap({
      'receipt': await MultipartFile.fromFile(imagePath),
    });
    final response = await _dio.post('/ai/scan-receipt', data: formData);
    return response.data;
  }

  Future<Map<String, dynamic>> askWarrantyAssistant(String query) async {
    final response = await _dio.post('/ai/warranty-assistant', data: {'query': query});
    return response.data;
  }

  Future<Map<String, dynamic>> estimateValue(Map<String, dynamic> data) async {
    final response = await _dio.post('/ai/estimate-value', data: data);
    return response.data;
  }
}
