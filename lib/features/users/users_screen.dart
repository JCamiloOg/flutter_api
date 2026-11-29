import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_api/core/network/api_client.dart';
import 'package:flutter_api/features/users/models/user_model.dart';
import 'package:flutter_api/features/users/services/users_services.dart';
import 'package:flutter_api/shared/app_theme.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _usersService = UsersServices(ApiClient());
  final _searchCtrl = TextEditingController();

  List<UserModel> _users = [];
  List<RoleSummary> _roles = [];
  List<DocumentTypeSummary> _documentTypes = [];
  String _searchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final d = date.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await _usersService.getUsers();
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final rawUsers = decoded['users'] as List<dynamic>? ?? [];
        final rawRoles = decoded['roles'] as List<dynamic>? ?? [];
        final rawDocTypes = decoded['documentTypes'] as List<dynamic>? ?? [];

        setState(() {
          _users = rawUsers
              .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
              .toList();
          _roles = rawRoles
              .map((e) => RoleSummary.fromJson(e as Map<String, dynamic>))
              .toList();
          _documentTypes = rawDocTypes
              .map(
                (e) => DocumentTypeSummary.fromJson(e as Map<String, dynamic>),
              )
              .toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              decoded['message']?.toString() ?? 'Error al cargar usuarios';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de conexión: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleUserStatus(UserModel user) async {
    final nextStatus = !user.status;
    try {
      final res = await _usersService.updateUserStatus(
        user.identityDocument,
        status: nextStatus,
      );
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final msg =
          decoded['message']?.toString() ?? 'Estado del usuario actualizado';

      if (res.statusCode >= 200 && res.statusCode < 300) {
        _showSnackBar(msg);
        await _loadUsers();
      } else {
        _showSnackBar(msg, isError: true);
      }
    } catch (e) {
      _showSnackBar('Error de conexión: $e', isError: true);
    }
  }

  Future<void> _showUserDetail(String identityDocument) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return FutureBuilder(
          future: _usersService.getUserByDocument(identityDocument),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Cargando información del usuario...'),
                  ],
                ),
              );
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 40,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text('No se pudo cargar el detalle: ${snapshot.error}'),
                  ],
                ),
              );
            }

            final res = snapshot.data!;
            final decoded = jsonDecode(res.body) as Map<String, dynamic>;

            if (res.statusCode < 200 || res.statusCode >= 300) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  decoded['message']?.toString() ?? 'Usuario no encontrado',
                ),
              );
            }

            final user = UserModel.fromJson(
              decoded['users'] as Map<String, dynamic>,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.fullName,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      _StatusBadge(isActive: user.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.role?.name ?? 'Sin rol asignado',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (user.role?.description != null &&
                      user.role!.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      user.role!.description!,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.colors.appMuted),
                    ),
                  ],
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.badge_outlined,
                    label: 'Documento',
                    value:
                        '${user.documentType?.documentType ?? 'Doc.'}: ${user.identityDocument}',
                  ),
                  _DetailRow(
                    icon: Icons.email_outlined,
                    label: 'Correo electrónico',
                    value: user.email,
                  ),
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Teléfono',
                    value: user.phone,
                  ),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Dirección',
                    value: (user.address != null && user.address!.isNotEmpty)
                        ? user.address!
                        : 'No registrada',
                  ),
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Fecha de registro',
                    value: _formatDate(user.createdAt),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openUserForm({UserModel? existing}) async {
    final isEdit = existing != null;
    final formKey = GlobalKey<FormState>();

    final docCtrl = TextEditingController(
      text: existing?.identityDocument ?? '',
    );
    final firstNameCtrl = TextEditingController(
      text: existing?.firstName ?? '',
    );
    final lastNameCtrl = TextEditingController(text: existing?.lastName ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    final passwordCtrl = TextEditingController();

    int? selectedDocTypeId =
        existing?.documentTypeId ??
        (_documentTypes.isNotEmpty ? _documentTypes.first.id : null);
    int? selectedRoleId = existing?.roleId;
    bool obscurePassword = true;
    bool isSubmitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isEdit ? 'Editar usuario' : 'Nuevo usuario',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue:
                          _documentTypes.any((d) => d.id == selectedDocTypeId)
                          ? selectedDocTypeId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de documento *',
                        prefixIcon: Icon(Icons.credit_card_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: _documentTypes
                          .map(
                            (doc) => DropdownMenuItem<int>(
                              value: doc.id,
                              child: Text(doc.documentType),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setModalState(() => selectedDocTypeId = value);
                      },
                      validator: (v) =>
                          v == null ? 'Selecciona un tipo de documento' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: docCtrl,
                      enabled: !isEdit,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Número de documento *',
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: const OutlineInputBorder(),
                        helperText: isEdit
                            ? 'El documento de identidad no se puede modificar'
                            : null,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingresa el número de documento'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: firstNameCtrl,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nombres *',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingresa los nombres'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: lastNameCtrl,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Apellidos *',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingresa los apellidos'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico *',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final value = v?.trim() ?? '';
                        if (value.isEmpty) return 'Ingresa el correo';
                        if (!value.contains('@') || !value.contains('.')) {
                          return 'Ingresa un correo electrónico válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Teléfono *',
                        prefixIcon: Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingresa el teléfono'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: addressCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Dirección (opcional)',
                        prefixIcon: Icon(Icons.location_on_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int?>(
                      initialValue:
                          (selectedRoleId == null ||
                              _roles.any((r) => r.id == selectedRoleId))
                          ? selectedRoleId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Rol (opcional)',
                        prefixIcon: Icon(Icons.admin_panel_settings_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Sin rol / Cliente'),
                        ),
                        ..._roles.map(
                          (role) => DropdownMenuItem<int?>(
                            value: role.id,
                            child: Text(role.name),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setModalState(() => selectedRoleId = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: obscurePassword,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: isEdit
                            ? 'Nueva contraseña (dejar vacío para mantener)'
                            : 'Contraseña (opcional)',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setModalState(
                              () => obscurePassword = !obscurePassword,
                            );
                          },
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setModalState(() => isSubmitting = true);

                              final doc = docCtrl.text.trim();
                              final firstName = firstNameCtrl.text.trim();
                              final lastName = lastNameCtrl.text.trim();
                              final email = emailCtrl.text.trim();
                              final phone = phoneCtrl.text.trim();
                              final address = addressCtrl.text.trim();
                              final password = passwordCtrl.text.trim();
                              final docTypeId = selectedDocTypeId!;

                              try {
                                final res = isEdit
                                    ? await _usersService.updateUser(
                                        existing.identityDocument,
                                        documentTypeId: docTypeId,
                                        firstName: firstName,
                                        lastName: lastName,
                                        email: email,
                                        phone: phone,
                                        address: address,
                                        password: password,
                                        roleId: selectedRoleId,
                                      )
                                    : await _usersService.createUser(
                                        identityDocument: doc,
                                        documentTypeId: docTypeId,
                                        firstName: firstName,
                                        lastName: lastName,
                                        email: email,
                                        phone: phone,
                                        address: address,
                                        password: password,
                                        roleId: selectedRoleId,
                                      );

                                final decoded = jsonDecode(
                                  res.body,
                                ) as Map<String, dynamic>;
                                final msg =
                                    decoded['message']?.toString() ??
                                    (isEdit
                                        ? 'Usuario actualizado'
                                        : 'Usuario registrado');

                                if (res.statusCode >= 200 &&
                                    res.statusCode < 300) {
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  _showSnackBar(msg);
                                  await _loadUsers();
                                } else {
                                  setModalState(() => isSubmitting = false);
                                  _showSnackBar(msg, isError: true);
                                }
                              } catch (e) {
                                setModalState(() => isSubmitting = false);
                                _showSnackBar(
                                  'Error de conexión: $e',
                                  isError: true,
                                );
                              }
                            },
                      child: isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isEdit ? 'Guardar cambios' : 'Registrar'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar usuario'),
        content: Text(
          '¿Seguro que deseas eliminar a "${user.fullName}" (${user.identityDocument})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final res = await _usersService.deleteUser(user.identityDocument);
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final msg = decoded['message']?.toString() ?? 'Usuario eliminado';

      if (res.statusCode >= 200 && res.statusCode < 300) {
        _showSnackBar(msg);
        await _loadUsers();
      } else {
        _showSnackBar(msg, isError: true);
      }
    } catch (e) {
      _showSnackBar('Error al eliminar: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.toLowerCase();
    final filteredUsers = query.isEmpty
        ? _users
        : _users.where((u) {
            return u.fullName.toLowerCase().contains(query) ||
                u.identityDocument.toLowerCase().contains(query) ||
                u.email.toLowerCase().contains(query);
          }).toList();

    final activeCount = _users.where((u) => u.status).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuarios'),
        actions: [
          IconButton(
            onPressed: _loadUsers,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openUserForm(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Nuevo usuario'),
      ),
      body: _buildBody(filteredUsers, activeCount),
    );
  }

  Widget _buildBody(List<UserModel> filteredUsers, int activeCount) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadUsers,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (_users.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadUsers,
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.65,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    const Text('No hay usuarios registrados'),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _openUserForm(),
                      icon: const Icon(Icons.person_add_alt_1),
                      label: const Text('Registrar usuario'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUsers,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: filteredUsers.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              children: [
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Usuarios activos',
                              style: TextStyle(color: context.colors.appText),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$activeCount / ${_users.length}',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Chip(
                          label: Text('${_users.length} registros'),
                          backgroundColor: context.colors.appSurfaceAlt,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Buscar por nombre, documento o correo...',
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                      isDense: true,
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            );
          }

          final user = filteredUsers[index - 1];
          final docPrefix = user.documentType?.documentType ?? 'Doc';

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () => _showUserDetail(user.identityDocument),
              leading: CircleAvatar(
                backgroundColor: user.status ? null : Colors.grey.shade300,
                child: Icon(
                  Icons.person_outline,
                  color: user.status ? null : Colors.grey.shade700,
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      user.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: user.status ? null : context.colors.appMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(isActive: user.status),
                ],
              ),
              subtitle: Text(
                '$docPrefix: ${user.identityDocument} • ${user.role?.name ?? 'Sin rol'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _openUserForm(existing: user);
                  } else if (value == 'status') {
                    _toggleUserStatus(user);
                  } else if (value == 'delete') {
                    _confirmDelete(user);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Editar'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'status',
                    child: ListTile(
                      leading: Icon(
                        user.status
                            ? Icons.block_outlined
                            : Icons.check_circle_outline,
                      ),
                      title: Text(user.status ? 'Desactivar' : 'Activar'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline, color: Colors.red),
                      title: Text('Eliminar'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isActive;

  const _StatusBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.red.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Activo' : 'Inactivo',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.green.shade700 : Colors.red.shade700,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.grey.shade600),
                ),
                Text(value, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
