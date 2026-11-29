import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_api/core/network/api_client.dart';
import 'package:flutter_api/features/suppliers_category/services/suppliers_category_services.dart';
import 'package:flutter_api/shared/app_theme.dart';

class SuppliersCategoryScreen extends StatefulWidget {
  const SuppliersCategoryScreen({super.key, this.apiClient});

  final ApiClient? apiClient;

  @override
  State<SuppliersCategoryScreen> createState() =>
      _SuppliersCategoryScreenState();
}

class _SuppliersCategoryScreenState extends State<SuppliersCategoryScreen> {
  late final SuppliersCategoryService _service;
  late Future<List<SupplierCategory>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _service = SuppliersCategoryService(widget.apiClient ?? ApiClient());
    _loadCategories();
  }

  void _loadCategories() {
    _categoriesFuture = _fetchCategories();
  }

  Future<List<SupplierCategory>> _fetchCategories() async {
    final response = await _service.getSupplierCategories();
    _ensureSuccess(response, 'cargar las categorías');

    final body = jsonDecode(response.body);
    if (body is! Map<String, dynamic> || body['suppliersCategory'] is! List) {
      throw const FormatException(
        'La respuesta de categorías de proveedores no es válida.',
      );
    }

    return (body['suppliersCategory'] as List).map((category) {
      if (category is! Map<String, dynamic>) {
        throw const FormatException(
          'Formato de categoría de proveedor inválido.',
        );
      }
      return SupplierCategory.fromJson(category);
    }).toList();
  }

  Future<void> _openCategoryForm({SupplierCategory? category}) async {
    final values = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _SupplierCategoryFormDialog(category: category),
    );

    if (values == null || !mounted) return;

    try {
      if (category == null) {
        final response = await _service.createSupplierCategory(
          name: values['name']!,
          description: values['description']!,
        );
        _ensureSuccess(response, 'crear la categoría');
      } else {
        final response = await _service.updateSupplierCategory(
          id: category.id,
          name: values['name']!,
          description: values['description']!,
        );
        _ensureSuccess(response, 'actualizar la categoría');
      }
      if (!mounted) return;
      setState(_loadCategories);
      _showMessage(
        category == null
            ? 'Categoría creada correctamente.'
            : 'Categoría actualizada correctamente.',
      );
    } catch (error) {
      if (mounted) _showMessage(error.toString());
    }
  }

  Future<void> _deleteCategory(SupplierCategory category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar categoría'),
        content: Text('¿Deseas eliminar "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final response = await _service.deleteSupplierCategory(category.id);
      _ensureSuccess(response, 'eliminar la categoría');
      if (!mounted) return;
      setState(_loadCategories);
      _showMessage('Categoría eliminada correctamente.');
    } catch (error) {
      if (mounted) _showMessage(error.toString());
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _ensureSuccess(http.Response response, String action) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final serverMessage = _getServerErrorMessage(response.body);
      final detail = serverMessage ?? 'HTTP ${response.statusCode}';
      throw HttpException('No se pudo $action: $detail.');
    }
  }

  String? _getServerErrorMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;

      final error = decoded['error'];
      if (error is Map<String, dynamic> && error['message'] is String) {
        return error['message'] as String;
      }

      return decoded['message'] is String ? decoded['message'] as String : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorías de proveedores')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCategoryForm,
        icon: const Icon(Icons.add),
        label: const Text('Nueva categoría'),
      ),
      body: FutureBuilder<List<SupplierCategory>>(
        future: _categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _MessageState(
              icon: Icons.error_outline,
              message: 'No se pudieron cargar las categorías.',
              detail: snapshot.error.toString(),
              action: TextButton.icon(
                onPressed: () {
                  setState(_loadCategories);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            );
          }

          final categories = snapshot.data!;
          if (categories.isEmpty) {
            return const _MessageState(
              icon: Icons.category_outlined,
              message: 'No hay categorías de proveedores registradas.',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(_loadCategories);
              await _categoriesFuture;
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: categories.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: context.colors.appSurfaceAlt,
                      child: const Icon(Icons.category_outlined),
                    ),
                    title: Text(category.name),
                    subtitle: Text(
                      category.description?.isNotEmpty == true
                          ? category.description!
                          : 'ID: ${category.id}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Editar',
                          onPressed: () =>
                              _openCategoryForm(category: category),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'Eliminar',
                          onPressed: () => _deleteCategory(category),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _SupplierCategoryFormDialog extends StatefulWidget {
  const _SupplierCategoryFormDialog({this.category});

  final SupplierCategory? category;

  @override
  State<_SupplierCategoryFormDialog> createState() =>
      _SupplierCategoryFormDialogState();
}

class _SupplierCategoryFormDialogState
    extends State<_SupplierCategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.category?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    return AlertDialog(
      title: Text(category == null ? 'Nueva categoría' : 'Editar categoría'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Ingresa un nombre.'
                  : null,
            ),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, {
              'name': _nameController.text.trim(),
              'description': _descriptionController.text.trim(),
            });
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? detail;
  final Widget? action;

  const _MessageState({
    required this.icon,
    required this.message,
    this.detail,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: context.colors.appMuted),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (detail != null) ...[
              const SizedBox(height: 8),
              Text(
                detail!,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colors.appMuted),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    );
  }
}
