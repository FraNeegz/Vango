import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerAddCooperativeService {
  final String baseUrl; // e.g. "https://vangoph.com/api"

  OwnerAddCooperativeService({required this.baseUrl});

  /// Add a cooperative
  Future<Map<String, dynamic>> addCooperative({
    required String name,
    required String address,
    String status = 'active',
  }) async {
    final url = Uri.parse('$baseUrl/add_cooperative.php');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "address": address,
          "status": status.toLowerCase(),
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Server returned ${response.statusCode}"
        };
      }
    } catch (e) {
      return {"success": false, "message": "Request failed: $e"};
    }
  }
}
