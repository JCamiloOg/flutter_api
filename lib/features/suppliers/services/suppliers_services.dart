import 'package:flutter_api/core/network/api_client.dart';
import 'package:http/http.dart' as http;

class SupplierServices {
  final ApiClient _api;

  SupplierServices(this._api);

  // GET
  Future<http.Response> getSuppliers() async {
    return await _api.get('/supplier');
  }

  // POST
  Future<http.Response> createSupplier(Map<String, dynamic> body) async {
    return await _api.post('/supplier/create', body: body);
  }

  // PUT
  Future<http.Response> updateSupplier(
    String idSupplier,
    Map<String, dynamic> body,
  ) async {
    return await _api.put('/supplier/$idSupplier', body: body);
  }

  // DELETE
  Future<http.Response> deleteSupplier(String idSupplier) async {
    return await _api.delete('/supplier/$idSupplier');
  }
}