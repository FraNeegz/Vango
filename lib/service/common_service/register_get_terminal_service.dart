import 'dart:convert';
import 'package:http/http.dart' as http;

class RegisterGetTerminalService {
  final String baseUrl = "https://vangoph.com/api"; // ✅ hosted API

  /// Fetch all terminals with normalized types
  Future<List<Map<String, dynamic>>> getTerminals() async {
    final url = Uri.parse("$baseUrl/get_terminals.php");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data["success"] == true && data["terminals"] != null) {
          // Normalize: ensure terminalId is int, terminalName is string
          return (data["terminals"] as List).map<Map<String, dynamic>>((e) {
            return {
              "terminalId": int.tryParse(e["terminalId"].toString()) ?? 0,
              "terminalName": e["terminalName"].toString(),
            };
          }).toList();
        } else {
          throw Exception(data["message"] ?? "Failed to load terminals");
        }
      } else {
        throw Exception("HTTP error ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching terminals: $e");
    }
  }
}
