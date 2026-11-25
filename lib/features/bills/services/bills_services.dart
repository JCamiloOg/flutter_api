import 'package:flutter_api/core/network/api_client.dart';
import 'package:http/http.dart' as http;

class BillsServices {
  final ApiClient _api;

  BillsServices(this._api);

  Future<http.Response> getBills() async {
    return await _api.get("/expenses");
  }
}
