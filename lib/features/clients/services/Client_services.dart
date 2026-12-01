import 'package:flutter_api/core/network/api_client.dart';
import 'package:http/http.dart' as http;

class ClientServices {
  final ApiClient _api;

  ClientServices(this._api);

  // GET - Obtener todos los clientes
  Future<http.Response> getClients() async {
    return await _api.get('/clients');
  }

  // GET - Obtener cliente por documento de identidad
  Future<http.Response> getClientById(String identityDocument) async {
    return await _api.get('/clients/$identityDocument');
  }

  // POST - Crear cliente
  Future<http.Response> createClient(Map<String, dynamic> body) async {
    return await _api.post('/clients', body: body);
  }

  // PUT - Actualizar cliente
  Future<http.Response> updateClient(
    String identityDocument,
    Map<String, dynamic> body,
  ) async {
    return await _api.put('/clients/$identityDocument', body: body);
  }

  // DELETE - Eliminar cliente
  Future<http.Response> deleteClient(String identityDocument) async {
    return await _api.delete('/clients/$identityDocument');
  }
}
