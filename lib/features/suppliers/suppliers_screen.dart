import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_api/core/network/api_client.dart';
import 'package:flutter_api/features/suppliers/services/suppliers_services.dart';
import 'package:flutter_api/shared/app_theme.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  final _supplierService = SupplierServices(ApiClient());
  List<dynamic> _proveedores = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    getSuppliers();
  }

  void _mostrarMensaje(String mensaje, {bool isError = false}) {
    if (!mounted) return;
    final c = context.colors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
          style: const TextStyle(fontWeight: FontWeight.w600, color: IsabelColors.brandWhite),
        ),
        backgroundColor: isError ? const Color(0xFFEF4444) : IsabelColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // 1. GET
  Future<void> getSuppliers() async {
    setState(() => _isLoading = true);
    try {
      final res = await _supplierService.getSuppliers();
      if (!mounted) return;
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        final lista = decoded is List
            ? decoded
            : (decoded['Supplier'] ?? decoded['suppliers'] ?? decoded['data'] ?? []);
        setState(() {
          _proveedores = lista is List ? lista : [];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        _mostrarMensaje('Error al cargar (${res.statusCode})', isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _mostrarMensaje('Error de conexión: $e', isError: true);
    }
  }

  // 2. POST
  Future<void> createSupplier(Map<String, dynamic> body) async {
    final res = await _supplierService.createSupplier(body);
    if (res.statusCode == 200 || res.statusCode == 201) {
      await getSuppliers();
      _mostrarMensaje('Proveedor registrado exitosamente');
    } else {
      _mostrarMensaje('No se pudo registrar (${res.statusCode})', isError: true);
    }
  }

  // 3. PUT
  Future<void> updateSupplier(String idSupplier, Map<String, dynamic> body) async {
    final res = await _supplierService.updateSupplier(idSupplier, body);
    if (res.statusCode == 200) {
      await getSuppliers();
      _mostrarMensaje('Proveedor actualizado exitosamente');
    } else {
      _mostrarMensaje('No se pudo actualizar (${res.statusCode})', isError: true);
    }
  }

  // 4. DELETE
  Future<void> deleteSupplier(String idSupplier) async {
    final res = await _supplierService.deleteSupplier(idSupplier);
    if (res.statusCode == 200) {
      await getSuppliers();
      _mostrarMensaje('Proveedor eliminado exitosamente');
    } else {
      _mostrarMensaje('No se pudo eliminar (${res.statusCode})', isError: true);
    }
  }

  void _abrirDetalle(Map<String, dynamic> p) {
    final c = context.colors;
    final estado = '${p['status'] ?? 'Active'}';
    final esActivo = estado == 'Active' || estado == 'Activo';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.appSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: c.appBorder,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Text(
              '${p['businessName'] ?? 'Sin razón social'}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.appText),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: esActivo
                    ? IsabelColors.brandSky.withValues(alpha: 0.15)
                    : const Color(0xFFEF4444).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                esActivo ? 'Activo' : 'Inactivo',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: esActivo ? IsabelColors.brandRoyal : const Color(0xFFEF4444),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _filaDetalle(Icons.badge_outlined, 'Documento / NIT', '${p['document'] ?? 'N/D'}'),
            _filaDetalle(Icons.apartment_outlined, 'Tipo', '${p['supplierType'] ?? 'N/D'}'),
            _filaDetalle(Icons.phone_outlined, 'Teléfono', '${p['phone'] ?? 'No registrado'}'),
            _filaDetalle(Icons.email_outlined, 'Correo', '${p['email'] ?? 'No registrado'}'),
            _filaDetalle(Icons.location_on_outlined, 'Dirección', '${p['address'] ?? 'No registrada'}'),
          ],
        ),
      ),
    );
  }

  Widget _filaDetalle(IconData icon, String label, String valor) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.appMuted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: c.appMuted)),
                Text(
                  valor,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.appText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _abrirFormulario({Map<String, dynamic>? proveedor}) {
    final c = context.colors;
    final esEdicion = proveedor != null;
    final docCtrl = TextEditingController(text: '${proveedor?['document'] ?? ''}');
    final nombreCtrl = TextEditingController(text: '${proveedor?['businessName'] ?? ''}');
    final telCtrl = TextEditingController(text: '${proveedor?['phone'] ?? ''}');
    final emailCtrl = TextEditingController(text: '${proveedor?['email'] ?? ''}');
    final dirCtrl = TextEditingController(text: '${proveedor?['address'] ?? ''}');
    String tipoPersona = '${proveedor?['supplierType'] ?? 'Jurídica'}';
    bool guardado = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.appSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: c.appBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Text(
                  esEdicion ? 'Editar proveedor' : 'Nuevo proveedor',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.appText),
                ),
                const SizedBox(height: 14),
                if (!esEdicion) ...[
                  TextField(
                    controller: docCtrl,
                    decoration: _inputDeco('Documento / NIT', Icons.badge_outlined),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: nombreCtrl,
                  decoration: _inputDeco('Razón social / Nombre', Icons.storefront_outlined),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: telCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDeco('Teléfono', Icons.phone_outlined),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDeco('Correo electrónico', Icons.email_outlined),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dirCtrl,
                  decoration: _inputDeco('Dirección', Icons.location_on_outlined),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: tipoPersona,
                  decoration: _inputDeco('Tipo de persona', Icons.apartment_outlined),
                  items: const [
                    DropdownMenuItem(value: 'Jurídica', child: Text('Jurídica')),
                    DropdownMenuItem(value: 'Natural', child: Text('Natural')),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => tipoPersona = v);
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: IsabelColors.brandRoyal,
                      foregroundColor: IsabelColors.brandWhite,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: guardado
                        ? null
                        : () async {
                            if (nombreCtrl.text.trim().isEmpty ||
                                (!esEdicion && docCtrl.text.trim().isEmpty)) {
                              _mostrarMensaje('Completa documento y razón social', isError: true);
                              return;
                            }
                            setModalState(() => guardado = true);
                            Navigator.pop(sheetCtx);

                            if (esEdicion) {
                              await updateSupplier('${proveedor['document']}', {
                                'supplierInfo': {
                                  'supplierType': tipoPersona,
                                  'businessName': nombreCtrl.text.trim(),
                                  'phone': telCtrl.text.trim(),
                                  'email': emailCtrl.text.trim(),
                                  'address': dirCtrl.text.trim().isEmpty ? null : dirCtrl.text.trim(),
                                  'status': proveedor['status'] ?? 'Active',
                                },
                              });
                            } else {
                              await createSupplier({
                                'supplierInfo': {
                                  'document': docCtrl.text.trim(),
                                  'documentTypeId': 1,
                                  'supplierType': tipoPersona,
                                  'businessName': nombreCtrl.text.trim(),
                                  'isImported': false,
                                  'phone': telCtrl.text.trim(),
                                  'email': emailCtrl.text.trim(),
                                  'address': dirCtrl.text.trim().isEmpty ? null : dirCtrl.text.trim(),
                                },
                                'categories': [1],
                              });
                            }
                          },
                    child: Text(
                      esEdicion ? 'Guardar cambios' : 'Registrar',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) {
    final c = context.colors;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20, color: c.appMuted),
      filled: true,
      fillColor: c.appSurfaceAlt,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.appBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.appBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: IsabelColors.brandSky, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final activos = _proveedores.where((p) {
      final s = '${p['status'] ?? 'Active'}';
      return s == 'Active' || s == 'Activo';
    }).length;

    return Scaffold(
      backgroundColor: c.appBg,
      appBar: AppBar(
        backgroundColor: c.appBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Proveedores',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: c.appText),
        ),
        actions: [
          IconButton(
            onPressed: getSuppliers,
            icon: Icon(Icons.refresh, color: c.appText),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: IsabelColors.brandRoyal,
        foregroundColor: IsabelColors.brandWhite,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proveedor', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: RefreshIndicator(
        onRefresh: getSuppliers,
        color: IsabelColors.brandSky,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: c.appSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.appBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Proveedores activos', style: TextStyle(fontSize: 12, color: c.appMuted)),
                      const SizedBox(height: 2),
                      Text(
                        '$activos',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c.appText),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: c.appSurfaceAlt,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.appBorder),
                    ),
                    child: Text(
                      '${_proveedores.length} registros',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.appText),
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator(color: IsabelColors.brandSky)),
              )
            else if (_proveedores.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: Text('No hay proveedores registrados.', style: TextStyle(color: c.appMuted)),
                ),
              )
            else
              ..._proveedores.map((raw) {
                final p = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
                final doc = '${p['document'] ?? ''}';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: c.appSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.appBorder),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                    onTap: () => _abrirDetalle(p),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: c.appSurfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.appBorder.withValues(alpha: 0.5)),
                      ),
                      child: const Icon(Icons.local_shipping_outlined, color: IsabelColors.brandRoyal),
                    ),
                    title: Text(
                      '${p['businessName'] ?? 'Sin nombre'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: c.appText),
                    ),
                    subtitle: Text(
                      '$doc • ${p['supplierType'] ?? 'N/D'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: c.appMuted),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${p['phone'] ?? ''}',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: c.appText),
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert, color: c.appMuted),
                          color: c.appSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: c.appBorder),
                          ),
                          onSelected: (accion) {
                            if (accion == 'edit') {
                              _abrirFormulario(proveedor: p);
                            } else if (accion == 'delete') {
                              deleteSupplier(doc);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 18, color: c.appText),
                                  const SizedBox(width: 8),
                                  Text('Editar', style: TextStyle(color: c.appText)),
                                ],
                              ),
                            ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(Icons.delete_outline, size: 18, color: Color(0xFFEF4444)),
                                const SizedBox(width: 8),
                                const Text('Eliminar', style: TextStyle(color: Color(0xFFEF4444))),
                              ],
                            ),
                          ),
                          ],
                        ),
                      ],
                    ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}