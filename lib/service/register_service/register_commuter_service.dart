import 'dart:convert';
import 'package:http/http.dart' as http;

class RegisterCommuterService {
  final String baseUrl; // e.g. "https://vangoph.com/api"

  RegisterCommuterService({required this.baseUrl});

  /// Register a new commuter
  Future<Map<String, dynamic>> registerCommuter({
    required String username,
    required String password,
    required String firstname,
    String? middlename,
    required String lastname,
    required String gender,
    String? birthdate, // format: YYYY-MM-DD
    String? address,
    String? contactNumber,
    String? email,
  }) async {
    final url = Uri.parse('$baseUrl/register_commuter.php'); // 👈 adjust filename if needed

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "username": username,
          "password": password,
          "firstname": firstname,
          "middlename": middlename ?? "",
          "lastname": lastname,
          "gender": gender,
          "birthdate": birthdate ?? "",
          "address": address ?? "",
          "contactNumber": contactNumber ?? "",
          "email": email ?? "",
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data; // { success: true/false, message: "..." }
      } else {
        return {
          "success": false,
          "message": "Server returned ${response.statusCode}"
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Request failed: $e",
      };
    }
  }
}
