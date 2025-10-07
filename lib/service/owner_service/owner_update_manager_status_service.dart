import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerUpdateManagerStatusService {
  static const String _url =
      "https://vangoph.com/api/update_manager_status.php";
  // ✅ Always use the format hostname/api/script-name.php

  /// Updates a manager's status (Active / Inactive)
  static Future<Map<String, dynamic>> updateStatus({
    required int managerId,
    required String status,
  }) async {
    try {
      final uri = Uri.parse(_url);

      // Normalize input just in case
      final normalizedStatus =
          status.toLowerCase() == "active" ? "Active" : "Inactive";

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'managerId': managerId.toString(),
          'status': normalizedStatus,
        },
      );

      // Optional: helpful debug prints
      print('🔹 POST to: $_url');
      print('🔹 Body: managerId=$managerId, status=$normalizedStatus');
      print('🔹 Response code: ${response.statusCode}');
      print('🔹 Response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic>) return data;
          return {
            'success': false,
            'message': 'Invalid response structure',
            'raw': response.body,
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Invalid JSON response: $e',
            'raw': response.body,
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
          'raw': response.body,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
