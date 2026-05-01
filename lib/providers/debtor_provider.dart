import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/debtor.dart';

class DebtorProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Debtor> _debtors = [];
  Map<String, dynamic> _dashboardData = {};
  Map<String, dynamic> _statsData = {};
  bool _isLoading = false;
  
  // Pagination
  int _currentPage = 1;
  int _lastPage = 1;
  int _totalDebtors = 0;

  List<Debtor> get debtors => _debtors;
  Map<String, dynamic> get dashboardData => _dashboardData;
  Map<String, dynamic> get statsData => _statsData;
  bool get isLoading => _isLoading;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get totalDebtors => _totalDebtors;

  Future<void> fetchDashboard() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.getDashboard();
      if (response.statusCode == 200) {
        _dashboardData = response.data['data'] ?? {};
      }
    } catch (e) {
      debugPrint("Dashboard error: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchStatistics({String period = '30d'}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.getStatistics(period: period);
      if (response.statusCode == 200) {
        _statsData = response.data['data'] ?? {};
      }
    } catch (e) {
      debugPrint("Statistics error: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchDebtors({int page = 1, String? search, String filter = 'all'}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.getDebtors(page: page, search: search, filter: filter);
      if (response.statusCode == 200) {
        final List data = response.data['data'] ?? [];
        _debtors = data.map((json) => Debtor.fromJson(json)).toList();
        
        final meta = response.data['meta'];
        if (meta != null) {
          _currentPage = meta['current_page'] ?? 1;
          _lastPage = meta['last_page'] ?? 1;
          _totalDebtors = meta['total'] ?? 0;
        }
      }
    } catch (e) {
      debugPrint("Fetch debtors error: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addDebtor(String name, String? familyName, double initialAmount) async {
    try {
      final response = await _apiService.createDebtor(name, familyName, initialAmount);
      if (response.statusCode == 201) {
        fetchDebtors();
        fetchDashboard();
        return true;
      }
    } catch (e) {
      debugPrint("Add debtor error: $e");
    }
    return false;
  }

  Future<bool> updateDebtor(int id, String name, String? familyName) async {
    try {
      final response = await _apiService.updateDebtor(id, name, familyName);
      if (response.statusCode == 200) {
        fetchDebtors(page: _currentPage);
        return true;
      }
    } catch (e) {
      debugPrint("Update debtor error: $e");
    }
    return false;
  }

  Future<bool> clearHistory(int id) async {
    try {
      final response = await _apiService.clearDebtorHistory(id);
      if (response.statusCode == 200) {
        fetchDashboard();
        return true;
      }
    } catch (e) {
      debugPrint("Clear history error: $e");
    }
    return false;
  }

  Future<bool> addTransaction(int debtorId, double amount, String? note, bool isSettle) async {
    try {
      final response = isSettle 
          ? await _apiService.settleDebt(debtorId, amount, note)
          : await _apiService.addDebt(debtorId, amount, note);
      
      if (response.statusCode == 201) {
        fetchDashboard();
        fetchDebtors(page: _currentPage);
        return true;
      }
    } catch (e) {
      debugPrint("Transaction error: $e");
    }
    return false;
  }

  Future<Debtor?> getDebtorDetails(int id) async {
    try {
      final response = await _apiService.getDebtorDetails(id);
      if (response.statusCode == 200) {
        return Debtor.fromJson(response.data);
      }
    } catch (e) {
      debugPrint("Details error: $e");
    }
    return null;
  }
  
  Future<bool> deleteDebtor(int id) async {
    try {
      final response = await _apiService.deleteDebtor(id);
      if (response.statusCode == 200) {
        fetchDebtors();
        fetchDashboard();
        return true;
      }
    } catch (e) {
      debugPrint("Delete error: $e");
    }
    return false;
  }
}
