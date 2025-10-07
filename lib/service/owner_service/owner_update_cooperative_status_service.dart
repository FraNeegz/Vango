import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerUpdateCooperativeStatusService {
  static const String _url =
      'https://vangoph.com/api/update_cooperative_status.php';
  // ✅ Keep this consistent with your live endpoint format:
  // hostname/api/script-name.php

  /// Updates the status (Active / Inactive) of a cooperative.
  static Future<Map<String, dynamic>> updateStatus({
    required int cooperativeId,
    required String status,
  }) async {
    try {
      final uri = Uri.parse(_url);

      // Normalize status to ensure proper capitalization
      final normalizedStatus =
          status.toLowerCase() == "active" ? "Active" : "Inactive";

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'cooperativeId': cooperativeId.toString(),
          'status': normalizedStatus,
        },
      );

      // Optional: Debug info
      print('🔹 POST to: $_url');
      print('🔹 Body: cooperativeId=$cooperativeId, status=$normalizedStatus');
      print('🔹 Response code: ${response.statusCode}');
      print('🔹 Response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic>) return data;
          return {
            'success': false,
            'message': 'Invalid JSON structure',
            'raw': response.body
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Invalid JSON response: $e',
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
