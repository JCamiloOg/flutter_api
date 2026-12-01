import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_api/core/network/api_client.dart';
import 'package:flutter_api/features/clients/services/Client_services.dart';
import 'package:flutter_api/shared/app_theme.dart';

class ClientScreen extends StatefulWidget {
  const ClientScreen({super.key});

  @override
  State<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientScreen> {
  final _clientService = ClientServices(ApiClient());
  List<dynamic> _clientes = [];
  List<dynamic> _filtrados = [];
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();

  // Tipos de documento comunes (documentTypeId en la API)
  static const List<Map<String, dynamic>> _documentTypes = [
    {'id': 1, 'label': 'Cédula de Ciudadanía (CC)'},
    {'id': 2, 'label': 'Tarjeta de Identidad (TI)'},
    {'id': 3, 'label': 'Cédula de Extranjería (CE)'},
    {'id': 4, 'label': 'NIT'},
    {'id': 5, 'label': 'Pasaporte'},
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_aplicarFiltro);
    getClients();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _aplicarFiltro() {
    final q = _searchCtrl.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtrados = List.from(_clientes);
      } else {
        _filtrados = _clientes.where((c) {
          final fullName = '${c['fullName'] ?? ''}'.toLowerCase();
          final doc = '${c['identityDocument'] ?? ''}'.toLowerCase();
          final email = '${c['email'] ?? ''}'.toLowerCase();
          final phone = '${c['phone'] ?? ''}'.toLowerCase();
          return fullName.contains(q) ||
              doc.contains(q) ||
              email.contains(q) ||
              phone.contains(q);
        }).toList();
      }
    });
  }

  void _mostrarMensaje(String mensaje, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: IsabelColors.brandWhite,
          ),
        ),
        backgroundColor:
            isError ? const Color(0xFFEF4444) : IsabelColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _extraerMensajeError(String body, int statusCode, String fallback) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['message'] != null) {
        return '${decoded['message']}';
      }
    } catch (_) {}
    return '$fallback ($statusCode)';
  }

  // 1. GET
  Future<void> getClients() async {
    setState(() => _isLoading = true);
    try {
      final res = await _clientService.getClients();
      if (!mounted) return;
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        final lista = decoded is List
            ? decoded
            : (decoded['clients'] ?? decoded['data'] ?? []);
        setState(() {
          _clientes = lista is List ? lista : [];
          _isLoading = false;
        });
        _aplicarFiltro();
      } else {
        setState(() => _isLoading = false);
        _mostrarMensaje(
          _extraerMensajeError(
            res.body,
            res.statusCode,
            'Error al cargar clientes',
          ),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _mostrarMensaje('Error de conexión: $e', isError: true);
    }
  }

  // 2. POST
  Future<bool> createClient(Map<String, dynamic> body) async {
    try {
      final res = await _clientService.createClient(body);
      if (res.statusCode == 200 || res.statusCode == 201) {
        await getClients();
        _mostrarMensaje('Cliente registrado exitosamente');
        return true;
      } else {
        _mostrarMensaje(
          _extraerMensajeError(
            res.body,
            res.statusCode,
            'No se pudo registrar el cliente',
          ),
          isError: true,
        );
        return false;
      }
    } catch (e) {
      _mostrarMensaje('Error de conexión: $e', isError: true);
      return false;
    }
  }

  // 3. PUT
  Future<bool> updateClient(
    String identityDocument,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await _clientService.updateClient(identityDocument, body);
      if (res.statusCode == 200) {
        await getClients();
        _mostrarMensaje('Cliente actualizado exitosamente');
        return true;
      } else {
        _mostrarMensaje(
          _extraerMensajeError(
            res.body,
            res.statusCode,
            'No se pudo actualizar el cliente',
          ),
          isError: true,
        );
        return false;
      }
    } catch (e) {
      _mostrarMensaje('Error de conexión: $e', isError: true);
      return false;
    }
  }

  // 4. DELETE
  Future<void> deleteClient(String identityDocument) async {
    try {
      final res = await _clientService.deleteClient(identityDocument);
      if (res.statusCode == 200) {
        await getClients();
        _mostrarMensaje('Cliente eliminado exitosamente');
      } else {
        _mostrarMensaje(
          _extraerMensajeError(
            res.body,
            res.statusCode,
            'No se pudo eliminar el cliente',
          ),
          isError: true,
        );
      }
    } catch (e) {
      _mostrarMensaje('Error de conexión: $e', isError: true);
    }
  }

  void _confirmarEliminar(Map<String, dynamic> client) {
    final c = context.colors;
    final doc = '${client['identityDocument'] ?? ''}';
    final name = '${client['fullName'] ?? client['firstName'] ?? doc}';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.appSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Eliminar cliente',
          style: TextStyle(color: c.appText, fontWeight: FontWeight.w700),
        ),
        content: Text(
          '¿Seguro que deseas eliminar a "$name" (Doc: $doc)? Esta acción no se puede deshacer.',
          style: TextStyle(color: c.appMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar', style: TextStyle(color: c.appMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: IsabelColors.brandWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              deleteClient(doc);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _abrirDetalle(Map<String, dynamic> client) {
    final c = context.colors;
    final esActivo = client['status'] == true;
    final fullName =
        '${client['fullName'] ?? '${client['firstName'] ?? ''} ${client['lastName'] ?? ''}'.trim()}';
    final doc = '${client['identityDocument'] ?? ''}';
    final docType = '${client['documentType'] ?? ''}';
    final email = '${client['email'] ?? ''}';
    final phone = '${client['phone'] ?? ''}';
    final address = '${client['address'] ?? ''}';
    final totalOrders = client['totalOrders'] ?? 0;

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
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: c.appBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: IsabelColors.primary.withValues(alpha: 0.14),
                  child: Text(
                    fullName.isNotEmpty ? fullName[0].toUpperCase() : 'C',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: IsabelColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName.isNotEmpty ? fullName : 'Sin nombre',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: c.appText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        docType.isNotEmpty ? '$docType · $doc' : doc,
                        style: TextStyle(
                          fontSize: 13,
                          color: c.appMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: (esActivo
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444))
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    esActivo ? 'Activo' : 'Inactivo',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: esActivo
                          ? const Color(0xFF10B981)
                          : const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _filaDetalle(Icons.email_outlined, 'Correo', email),
            _filaDetalle(Icons.phone_outlined, 'Teléfono', phone),
            if (address.isNotEmpty)
              _filaDetalle(Icons.location_on_outlined, 'Dirección', address),
            _filaDetalle(
              Icons.shopping_bag_outlined,
              'Pedidos registrados',
              '$totalOrders',
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _abrirFormulario(client: client);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: IsabelColors.primary,
                      side: const BorderSide(color: IsabelColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _confirmarEliminar(client);
                    },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Eliminar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: IsabelColors.brandWhite,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaDetalle(IconData icon, String label, String value) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.appMuted),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.appMuted,
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '—',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.appText,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _abrirFormulario({Map<String, dynamic>? client}) {
    final c = context.colors;
    final esEdicion = client != null;

    final docCtrl = TextEditingController(
      text: esEdicion ? '${client['identityDocument'] ?? ''}' : '',
    );
    final firstNameCtrl = TextEditingController(
      text: esEdicion ? '${client['firstName'] ?? ''}' : '',
    );
    final lastNameCtrl = TextEditingController(
      text: esEdicion ? '${client['lastName'] ?? ''}' : '',
    );
    final emailCtrl = TextEditingController(
      text: esEdicion ? '${client['email'] ?? ''}' : '',
    );
    final phoneCtrl = TextEditingController(
      text: esEdicion ? '${client['phone'] ?? ''}' : '',
    );
    final addressCtrl = TextEditingController(
      text: esEdicion ? '${client['address'] ?? ''}' : '',
    );
    final passwordCtrl = TextEditingController();

    int selectedDocTypeId = 1;
    bool status = esEdicion ? (client['status'] == true) : true;
    bool guardando = false;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.appSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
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
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    esEdicion ? 'Editar cliente' : 'Nuevo cliente',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: c.appText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!esEdicion) ...[
                    DropdownButtonFormField<int>(
                      initialValue: selectedDocTypeId,
                      dropdownColor: c.appSurface,
                      style: TextStyle(color: c.appText, fontSize: 14),
                      decoration: _inputDecoration('Tipo de documento *'),
                      items: _documentTypes
                          .map(
                            (dt) => DropdownMenuItem<int>(
                              value: dt['id'] as int,
                              child: Text(dt['label'] as String),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedDocTypeId = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: docCtrl,
                      style: TextStyle(color: c.appText),
                      decoration: _inputDecoration('Documento de identidad *'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'El documento es obligatorio'
                          : null,
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: firstNameCtrl,
                          style: TextStyle(color: c.appText),
                          decoration: _inputDecoration('Nombre *'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Obligatorio'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: lastNameCtrl,
                          style: TextStyle(color: c.appText),
                          decoration: _inputDecoration('Apellido'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: c.appText),
                    decoration: _inputDecoration('Correo electrónico *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'El correo es obligatorio'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(color: c.appText),
                    decoration: _inputDecoration('Teléfono *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'El teléfono es obligatorio'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressCtrl,
                    style: TextStyle(color: c.appText),
                    decoration: _inputDecoration('Dirección'),
                  ),
                  if (!esEdicion) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: true,
                      style: TextStyle(color: c.appText),
                      decoration: _inputDecoration('Contraseña (opcional)'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Cliente activo',
                      style: TextStyle(
                        color: c.appText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    activeThumbColor: IsabelColors.primary,
                    value: status,
                    onChanged: (v) => setModalState(() => status = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: IsabelColors.primary,
                        foregroundColor: IsabelColors.brandWhite,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: guardando
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setModalState(() => guardando = true);

                              bool ok;
                              if (esEdicion) {
                                final body = <String, dynamic>{
                                  'firstName': firstNameCtrl.text.trim(),
                                  'lastName': lastNameCtrl.text.trim(),
                                  'email': emailCtrl.text.trim(),
                                  'phone': phoneCtrl.text.trim(),
                                  'address': addressCtrl.text.trim(),
                                  'status': status,
                                };
                                ok = await updateClient(
                                  '${client['identityDocument']}',
                                  body,
                                );
                              } else {
                                final body = <String, dynamic>{
                                  'identityDocument': docCtrl.text.trim(),
                                  'documentTypeId': selectedDocTypeId,
                                  'firstName': firstNameCtrl.text.trim(),
                                  'lastName': lastNameCtrl.text.trim(),
                                  'email': emailCtrl.text.trim(),
                                  'phone': phoneCtrl.text.trim(),
                                  'address': addressCtrl.text.trim(),
                                  'status': status,
                                };
                                if (passwordCtrl.text.trim().isNotEmpty) {
                                  body['password'] = passwordCtrl.text.trim();
                                }
                                ok = await createClient(body);
                              }

                              if (!ctx.mounted) return;
                              setModalState(() => guardando = false);
                              if (ok) Navigator.pop(ctx);
                            },
                      child: guardando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: IsabelColors.brandWhite,
                              ),
                            )
                          : Text(
                              esEdicion
                                  ? 'Guardar cambios'
                                  : 'Registrar cliente',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    final c = context.colors;
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: c.appMuted, fontSize: 13),
      filled: true,
      fillColor: c.appBg,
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
        borderSide: const BorderSide(color: IsabelColors.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.appBg,
      appBar: AppBar(
        backgroundColor: c.appSurface,
        elevation: 0,
        title: Text(
          'Clientes',
          style: TextStyle(
            color: c.appText,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            onPressed: getClients,
            icon: Icon(Icons.refresh_rounded, color: c.appText),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: IsabelColors.primary,
        foregroundColor: IsabelColors.brandWhite,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'Nuevo cliente',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              style: TextStyle(color: c.appText),
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, documento, correo o teléfono...',
                hintStyle: TextStyle(color: c.appMuted, fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded, color: c.appMuted),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: c.appMuted),
                        onPressed: () => _searchCtrl.clear(),
                      )
                    : null,
                filled: true,
                fillColor: c.appSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.appBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.appBorder),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: IsabelColors.primary,
                    ),
                  )
                : _filtrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.people_outline_rounded,
                              size: 56,
                              color: c.appMuted.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _searchCtrl.text.isNotEmpty
                                  ? 'No se encontraron clientes con ese filtro'
                                  : 'No hay clientes registrados',
                              style: TextStyle(
                                color: c.appMuted,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: IsabelColors.primary,
                        onRefresh: getClients,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                          itemCount: _filtrados.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final client =
                                _filtrados[index] as Map<String, dynamic>;
                            final fullName =
                                '${client['fullName'] ?? '${client['firstName'] ?? ''} ${client['lastName'] ?? ''}'.trim()}';
                            final doc = '${client['identityDocument'] ?? ''}';
                            final email = '${client['email'] ?? ''}';
                            final phone = '${client['phone'] ?? ''}';
                            final esActivo = client['status'] == true;

                            return InkWell(
                              onTap: () => _abrirDetalle(client),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: c.appSurface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: c.appBorder),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 22,
                                      backgroundColor: IsabelColors.primary
                                          .withValues(alpha: 0.14),
                                      child: Text(
                                        fullName.isNotEmpty
                                            ? fullName[0].toUpperCase()
                                            : 'C',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: IsabelColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  fullName.isNotEmpty
                                                      ? fullName
                                                      : 'Sin nombre',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                    color: c.appText,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: (esActivo
                                                          ? const Color(
                                                              0xFF10B981)
                                                          : const Color(
                                                              0xFFEF4444))
                                                      .withValues(alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  esActivo
                                                      ? 'Activo'
                                                      : 'Inactivo',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: esActivo
                                                        ? const Color(
                                                            0xFF10B981)
                                                        : const Color(
                                                            0xFFEF4444),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Doc: $doc · $phone',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: c.appMuted,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (email.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              email,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: c.appMuted,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: c.appMuted,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
