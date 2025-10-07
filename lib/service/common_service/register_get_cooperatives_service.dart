import 'dart:convert';
import 'package:http/http.dart' as http;

class RegisterGetCooperativeService {
  final String baseUrl = "https://vangoph.com/api"; // ✅ hosted API

  /// Fetch cooperatives by terminal ID with normalized types
  Future<List<Map<String, dynamic>>> getCooperativesByTerminal(int terminalId) async {
    final url = Uri.parse("$baseUrl/get_cooperatives.php?terminalId=$terminalId");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data["success"] == true && data["cooperatives"] != null) {
          // Normalize: ensure cooperativeId is int, name is string
          return (data["cooperatives"] as List).map<Map<String, dynamic>>((e) {
            return {
              "cooperativeId": int.tryParse(e["cooperativeId"].toString()) ?? 0,
              "name": e["name"].toString(),
              "address": e["address"]?.toString() ?? "",
              "status": e["status"]?.toString() ?? "Inactive",
            };
          }).toList();
        } else {
          throw Exception(data["message"] ?? "Failed to load cooperatives");
        }
      } else {
        throw Exception("HTTP error ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching cooperatives: $e");
    }
  }
}
