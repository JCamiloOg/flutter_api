import 'package:flutter_api/core/network/api_client.dart';
import 'package:http/http.dart' as http;

class SupplierCategory {
  final int id;
  final String name;
  final String? description;
  const SupplierCategory({
    required this.id,
    required this.name,
    this.description,
  });

  factory SupplierCategory.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final description = json['description'];
    if (id is! int || name is! String) {
      throw const FormatException(
        'Formato de categoría de proveedor inválido.',
      );
    }

    return SupplierCategory(id: id, name: name, description: description);
  }
}

class SuppliersCategoryService {
  final ApiClient _api;

  SuppliersCategoryService(this._api);

  Future<http.Response> getSupplierCategories() async {
    return await _api.get('/category-supplier');
  }

  Future<http.Response> createSupplierCategory({
    required String name,
    required String description,
  }) async {
    return await _api.post(
      '/category-supplier',
      body: {'name': name, 'description': description},
    );
  }

  Future<http.Response> updateSupplierCategory({
    required int id,
    required String name,
    required String description,
  }) async {
    return await _api.put(
      '/category-supplier/$id',
      body: {'name': name, 'description': description},
    );
  }

  Future<http.Response> deleteSupplierCategory(int id) async {
    return await _api.delete('/category-supplier/$id');
  }
}
