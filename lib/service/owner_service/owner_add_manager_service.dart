import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerAddManagerService {
  static const String baseUrl = "https://vangoph.com/api"; // 🔧 change to your server path

  static Future<Map<String, dynamic>> addManager({
    required String username,
    required String password,
    required String firstname,
    String? middlename,
    required String lastname,
    String? gender,
    String? birthdate,
    String? address,
    String? contactNumber,
    String? email,
    required int terminalId,
    String role = "manager",
    String status = "Active",
  }) async {
    final url = Uri.parse("$baseUrl/add_manager.php");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "password": password,
          "firstname": firstname,
          "middlename": middlename ?? "",
          "lastname": lastname,
          "gender": gender ?? "",
          "birthdate": birthdate ?? "",
          "address": address ?? "",
          "contactNumber": contactNumber ?? "",
          "email": email ?? "",
          "terminalId": terminalId,
          "role": role,
          "status": status,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}"
        };
      }
    } catch (e) {
      return {"success": false, "message": "Exception: $e"};
    }
  }
}
