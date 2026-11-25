import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_api/core/network/api_client.dart';
import 'package:flutter_api/features/bills/services/bills_services.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final _billsService = BillsServices(ApiClient());

  Future<void> getBills() async {
    final res = await _billsService.getBills();

    print(res.body);
  }

  @override
  void initState() {
    super.initState();

    getBills();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Gastos")),
      body: Padding(padding: const EdgeInsets.all(8.0), child: Column()),
    );
  }
}
