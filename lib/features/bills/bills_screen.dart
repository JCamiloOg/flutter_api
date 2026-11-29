import 'dart:convert';

import 'package:flutter_api/shared/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_api/core/network/api_client.dart';
import 'package:flutter_api/features/bills/models/bill_model.dart';
import 'package:flutter_api/features/bills/services/bills_services.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final _billsService = BillsServices(ApiClient());

  List<BillModel> _bills = [];
  List<CashRegisterSummary> _boxes = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  String _formatDate(DateTime date) {
    final d = date.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );

    return formatter.format(amount);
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

  Future<void> _loadBills() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _billsService.getBills(),
        _billsService.getBoxes(),
      ]);
      final res = results[0];
      final boxesRes = results[1];
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;

      List<CashRegisterSummary> loadedBoxes = _boxes;
      if (boxesRes.statusCode >= 200 && boxesRes.statusCode < 300) {
        final boxesDecoded = jsonDecode(boxesRes.body) as Map<String, dynamic>;
        final rawBoxes = boxesDecoded['Boxes'] as List<dynamic>? ?? [];
        loadedBoxes = rawBoxes
            .map((e) => CashRegisterSummary.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final rawList = decoded['Expenses'] as List<dynamic>? ?? [];
        setState(() {
          _bills = rawList
              .map((e) => BillModel.fromJson(e as Map<String, dynamic>))
              .toList();
          _boxes = loadedBoxes;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              decoded['message']?.toString() ?? 'Error al cargar gastos';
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

  Future<void> _showBillDetail(int id) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return FutureBuilder(
          future: _billsService.getBillById(id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Cargando detalle del gasto...'),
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
                  decoded['message']?.toString() ?? 'Gasto no encontrado',
                ),
              );
            }

            final bill = BillModel.fromJson(
              decoded['Expenses'] as Map<String, dynamic>,
            );

            return Padding(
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
                  Text(
                    bill.concept,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatCurrency(bill.amount),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.calendar_today,
                    label: 'Fecha',
                    value: _formatDate(bill.date),
                  ),
                  _DetailRow(
                    icon: Icons.point_of_sale,
                    label: 'Caja registradora',
                    value:
                        bill.cashRegister?.name ??
                        'Caja #${bill.cashRegisterId}',
                  ),
                  _DetailRow(
                    icon: Icons.person_outline,
                    label: 'Registrado por',
                    value: bill.user != null
                        ? '${bill.user!.fullName} (${bill.user!.identityDocument})'
                        : bill.userId,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openBillForm({BillModel? existing}) async {
    final isEdit = existing != null;
    final formKey = GlobalKey<FormState>();
    final conceptCtrl = TextEditingController(text: existing?.concept ?? '');
    final amountCtrl = TextEditingController(
      text: existing != null ? existing.amount.toStringAsFixed(2) : '',
    );
    int? selectedCashRegisterId =
        existing?.cashRegisterId ??
        (_boxes.isNotEmpty ? _boxes.first.id : null);
    DateTime selectedDate = existing?.date ?? DateTime.now();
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
                      isEdit ? 'Editar gasto' : 'Nuevo gasto',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: conceptCtrl,
                      autofocus: true,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Concepto',
                        prefixIcon: Icon(Icons.description_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingresa el concepto'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Monto',
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Ingresa un monto válido mayor a 0';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue:
                          _boxes.any((b) => b.id == selectedCashRegisterId)
                          ? selectedCashRegisterId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Caja registradora',
                        prefixIcon: Icon(Icons.point_of_sale_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: _boxes
                          .map(
                            (box) => DropdownMenuItem<int>(
                              value: box.id,
                              child: Text(box.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setModalState(() => selectedCashRegisterId = value);
                      },
                      validator: (v) =>
                          v == null ? 'Selecciona una caja registradora' : null,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setModalState(() => selectedDate = picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text('Fecha: ${_formatDate(selectedDate)}'),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setModalState(() => isSubmitting = true);

                              final concept = conceptCtrl.text.trim();
                              final amount = double.parse(
                                amountCtrl.text.trim(),
                              );
                              final cashRegisterId = selectedCashRegisterId!;

                              try {
                                final res = isEdit
                                    ? await _billsService.updateBill(
                                        existing.id,
                                        concept: concept,
                                        amount: amount,
                                        date: selectedDate,
                                        cashRegisterId: cashRegisterId,
                                      )
                                    : await _billsService.createBill(
                                        concept: concept,
                                        amount: amount,
                                        date: selectedDate,
                                        cashRegisterId: cashRegisterId,
                                      );

                                final decoded = jsonDecode(
                                  res.body,
                                ) as Map<String, dynamic>;
                                final msg =
                                    decoded['message']?.toString() ??
                                    (isEdit
                                        ? 'Gasto actualizado'
                                        : 'Gasto registrado');

                                if (res.statusCode >= 200 &&
                                    res.statusCode < 300) {
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  _showSnackBar(msg);
                                  await _loadBills();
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

  Future<void> _confirmDelete(BillModel bill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar gasto'),
        content: Text(
          '¿Seguro que deseas eliminar "${bill.concept}" por ${_formatCurrency(bill.amount)}?',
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
      final res = await _billsService.deleteBill(bill.id);
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final msg = decoded['message']?.toString() ?? 'Gasto eliminado';

      if (res.statusCode >= 200 && res.statusCode < 300) {
        _showSnackBar(msg);
        await _loadBills();
      } else {
        _showSnackBar(msg, isError: true);
      }
    } catch (e) {
      _showSnackBar('Error al eliminar: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = _bills.fold<double>(0, (sum, b) => sum + b.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos'),
        actions: [
          IconButton(
            onPressed: _loadBills,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openBillForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo gasto'),
      ),
      body: _buildBody(totalAmount),
    );
  }

  Widget _buildBody(double totalAmount) {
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
                onPressed: _loadBills,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (_bills.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadBills,
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.65,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    const Text('No hay gastos registrados'),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _openBillForm(),
                      icon: const Icon(Icons.add),
                      label: const Text('Registrar gasto'),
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
      onRefresh: _loadBills,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: _bills.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Card(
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
                          'Total de gastos',
                          style: TextStyle(color: context.colors.appText),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatCurrency(totalAmount),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Chip(
                      label: Text('${_bills.length} registros'),
                      backgroundColor: context.colors.appSurfaceAlt,
                    ),
                  ],
                ),
              ),
            );
          }

          final bill = _bills[index - 1];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () => _showBillDetail(bill.id),
              leading: CircleAvatar(child: const Icon(Icons.receipt_long)),
              title: Text(
                bill.concept,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${_formatDate(bill.date)} • Caja #${bill.cashRegisterId}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatCurrency(bill.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _openBillForm(existing: bill);
                      } else if (value == 'delete') {
                        _confirmDelete(bill);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Editar'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          title: Text('Eliminar'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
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
