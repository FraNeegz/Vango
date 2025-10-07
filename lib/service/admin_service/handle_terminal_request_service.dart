import 'dart:convert';
import 'package:http/http.dart' as http;

class TerminalRequestService {
  static const String _baseUrl = "https://vangoph.com/api"; // adjust if needed

  /// ✅ Process a terminal request (accept or deny)
  static Future<Map<String, dynamic>> processRequest({
    required int id,
    required bool isAccepted,
  }) async {
    final url = Uri.parse("$_baseUrl/process_terminal_request.php");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id": id,
          "isAccepted": isAccepted,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": data["success"] ?? false,
          "message": data["message"] ?? "No message",
        };
      } else {
        throw Exception("HTTP ${response.statusCode}");
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }
}
