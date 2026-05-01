import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://api.epizod.uz/api/v1'; 
  late Dio dio;

  ApiService() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        options.headers['Accept'] = 'application/json';
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        return handler.next(e);
      },
    ));
  }

  // Auth
  Future<Response> register({
    required String name,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String deviceName = 'mobile',
  }) async {
    return await dio.post('/auth/register', data: {
      'name': name,
      'phone': phone,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'device_name': deviceName,
    });
  }

  Future<Response> login(String phone, String password, {String deviceName = 'mobile'}) async {
    return await dio.post('/auth/login', data: {
      'phone': phone,
      'password': password,
      'device_name': deviceName,
    });
  }

  Future<Response> getMe() async {
    return await dio.get('/auth/me');
  }

  Future<Response> logout() async {
    return await dio.post('/auth/logout');
  }

  // Dashboard & Statistics
  Future<Response> getDashboard() async {
    return await dio.get('/dashboard');
  }

  Future<Response> getStatistics({String period = '30d', String? from, String? to}) async {
    return await dio.get('/statistics', queryParameters: {
      if (from != null && to != null) ...{
        'from': from,
        'to': to,
      } else ...{
        'period': period,
      }
    });
  }

  // Debtors
  Future<Response> getDebtors({
    int page = 1,
    String? search,
    String filter = 'all',
    int perPage = 15,
  }) async {
    return await dio.get('/debtors', queryParameters: {
      'page': page,
      'search': search ?? '',
      'filter': filter,
      'per_page': perPage,
    });
  }

  Future<Response> createDebtor(String name, String? familyName, double initialAmount) async {
    return await dio.post('/debtors', data: {
      'name': name,
      'family_name': familyName,
      'initial_amount': initialAmount,
    });
  }

  Future<Response> getDebtorDetails(int id) async {
    return await dio.get('/debtors/$id');
  }

  Future<Response> updateDebtor(int id, String name, String? familyName) async {
    return await dio.put('/debtors/$id', data: {
      'name': name,
      'family_name': familyName,
    });
  }

  Future<Response> deleteDebtor(int id) async {
    return await dio.delete('/debtors/$id');
  }

  Future<Response> clearDebtorHistory(int id) async {
    return await dio.post('/debtors/$id/clear-history');
  }

  // WebView uchun URL
  String getReportUrl(int id) {
    return '$baseUrl/debtors/$id/report';
  }

  // Debts (Transactions)
  Future<Response> searchDebts(String query) async {
    return await dio.get('/debts/search', queryParameters: {'q': query});
  }

  Future<Response> addDebt(int debtorId, double amount, String? note) async {
    return await dio.post('/debts/add', data: {
      'debtor_id': debtorId,
      'amount': amount,
      'note': note,
    });
  }

  Future<Response> settleDebt(int debtorId, double amount, String? note) async {
    return await dio.post('/debts/settle', data: {
      'debtor_id': debtorId,
      'amount': amount,
      'note': note,
    });
  }
}
