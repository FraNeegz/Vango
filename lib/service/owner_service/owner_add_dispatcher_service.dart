import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerAddDispatcherService {
  // 🔧 Update this to your actual API URL
  static const String _apiUrl = "https://vangoph.com/api/add_dispatcher.php";

  /// Adds a dispatcher account
  static Future<Map<String, dynamic>> addDispatcher({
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
    String status = "Active",
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        body: {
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
          "terminalId": terminalId.toString(),
          "status": status,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data; // {success: true/false, message: "...", dispatcherId: ...}
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}"
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Error: $e"
      };
    }
  }
}
