import 'package:flutter_api/core/network/api_client.dart';
import 'package:http/http.dart' as http;

class BillsServices {
  final ApiClient _api;

  BillsServices(this._api);

  /// GET /expenses
  Future<http.Response> getBills() async {
    return await _api.get('/expenses');
  }

  /// GET /boxes
  Future<http.Response> getBoxes() async {
    return await _api.get('/boxes');
  }

  /// GET /expenses/:idExpenses
  Future<http.Response> getBillById(int id) async {
    return await _api.get('/expenses/$id');
  }

  /// POST /expenses/create
  Future<http.Response> createBill({
    required String concept,
    required double amount,
    required DateTime date,
    required int cashRegisterId,
  }) async {
    return await _api.post(
      '/expenses/create',
      body: {
        'concept': concept,
        'amount': amount,
        'date': date.toIso8601String(),
        'cashRegisterId': cashRegisterId,
      },
    );
  }

  /// PUT /expenses/:idExpenses
  Future<http.Response> updateBill(
    int id, {
    String? concept,
    double? amount,
    DateTime? date,
    int? cashRegisterId,
  }) async {
    final body = <String, dynamic>{
      'concept': ?concept,
      'amount': ?amount,
      if (date != null) 'date': date.toIso8601String(),
      'cashRegisterId': ?cashRegisterId,
    };
    return await _api.put('/expenses/$id', body: body);
  }

  /// DELETE /expenses/:idExpenses
  Future<http.Response> deleteBill(int id) async {
    return await _api.delete('/expenses/$id');
  }
}
