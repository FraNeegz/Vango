import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerUpdateVanStatusService {
  static const String _url = "https://vangoph.com/api/set_van_status.php";
  // ✅ Keep this format: hostname/api/script-name.php

  /// Updates the status (Active / Inactive) of a van.
  ///
  /// Accepts either `status` ("Active"/"Inactive") or
  /// an equivalent boolean flag `active` (true/false).
  static Future<Map<String, dynamic>> updateStatus({
    required int vanId,
    required String status,
  }) async {
    try {
      final uri = Uri.parse(_url);

      // Normalize status just in case
      final normalizedStatus =
          status.toLowerCase() == "active" ? "Active" : "Inactive";

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'vanId': vanId.toString(),
          'status': normalizedStatus,
        },
      );

      // Debug prints (optional)
      print('🔹 POST to: $_url');
      print('🔹 Body: vanId=$vanId, status=$normalizedStatus');
      print('🔹 Response code: ${response.statusCode}');
      print('🔹 Response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic>) return data;
          return {
            'success': false,
            'message': 'Invalid response format',
            'raw': response.body
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Invalid JSON response',
            'raw': response.body
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
          'raw': response.body
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
