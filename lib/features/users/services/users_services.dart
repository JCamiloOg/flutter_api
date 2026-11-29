import 'package:flutter_api/core/network/api_client.dart';
import 'package:http/http.dart' as http;

class UsersServices {
  final ApiClient _api;

  UsersServices(this._api);

  /// GET /users (retorna users, roles y documentTypes)
  Future<http.Response> getUsers() async {
    return await _api.get('/users');
  }

  /// GET /users/:identityDocument
  Future<http.Response> getUserByDocument(String identityDocument) async {
    return await _api.get('/users/$identityDocument');
  }

  /// POST /users
  Future<http.Response> createUser({
    required String identityDocument,
    required int documentTypeId,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String? address,
    String? password,
    int? roleId,
  }) async {
    return await _api.post(
      '/users',
      body: {
        'userInfo': {
          'identityDocument': identityDocument,
          'documentTypeId': documentTypeId,
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phone': phone,
          if (address != null && address.isNotEmpty) 'address': address,
          if (password != null && password.isNotEmpty) 'password': password,
          if (roleId != null) 'roleId': roleId,
        },
      },
    );
  }

  /// PUT /users/:identityDocument
  Future<http.Response> updateUser(
    String identityDocument, {
    required int documentTypeId,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String? address,
    String? password,
    int? roleId,
  }) async {
    return await _api.put(
      '/users/$identityDocument',
      body: {
        'userInfo': {
          'documentTypeId': documentTypeId,
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phone': phone,
          'address': (address != null && address.isNotEmpty) ? address : null,
          'roleId': roleId,
          if (password != null && password.isNotEmpty) 'password': password,
        },
      },
    );
  }

  /// PATCH /users/status/:identityDocument
  Future<http.Response> updateUserStatus(
    String identityDocument, {
    required bool status,
  }) async {
    return await _api.patch(
      '/users/status/$identityDocument',
      body: {'status': status},
    );
  }

  /// DELETE /users/:identityDocument
  Future<http.Response> deleteUser(String identityDocument) async {
    return await _api.delete('/users/$identityDocument');
  }
}