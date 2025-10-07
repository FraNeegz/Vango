import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerAddDriverService {
  static const String baseUrl = "https://vangoph.com/api/add_driver.php"; 
  // ^ Change to your actual server/domain path

  static Future<Map<String, dynamic>> addDriver({
    required String username,
    required String password,
    required String firstname,
    String? middlename,
    required String lastname,
    String? birthdate,
    String? address,
    String? contactNumber,
    String? email,
    required String licenseNumber,
    required int vanId,
    required int cooperativeId,
    required String membershipIDNumber,
    required int terminalId,
  }) async {
    final url = Uri.parse("$baseUrl/owner_add_driver.php");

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
          "birthdate": birthdate,
          "address": address ?? "",
          "contactNumber": contactNumber ?? "",
          "email": email ?? "",
          "licenseNumber": licenseNumber,
          "vanId": vanId,
          "cooperativeId": cooperativeId,
          "membershipIDNumber": membershipIDNumber,
          "terminalId": terminalId,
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
      return {"success": false, "message": "Request failed: $e"};
    }
  }
}
