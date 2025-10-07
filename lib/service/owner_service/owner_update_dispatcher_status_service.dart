import 'dart:convert';
import 'package:http/http.dart' as http;

class UpdateDispatcherStatusService {
  static const String _url =
      'https://vangoph.com/api/update_dispatcher_status.php';
  // ✅ Make sure this matches your backend URL format: hostname/api/script-name.php

  /// Updates the status (Active / Inactive) of a dispatcher.
  static Future<Map<String, dynamic>> updateStatus({
  required int dispatcherId,
  required String status,
}) async {
  try {
    final uri = Uri.parse(_url);

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'dispatcherId': dispatcherId.toString(),
        'status': status,
      },
    );

    // 🧩 ADD THESE LINES
    print('🔹 POST to: $_url');
    print('🔹 Body: dispatcherId=$dispatcherId, status=$status');
    print('🔹 Response code: ${response.statusCode}');
    print('🔹 Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic>) return data;
      return {'success': false, 'message': 'Invalid JSON structure'};
    } else {
      return {
        'success': false,
        'message': 'Server error: ${response.statusCode}',
        'raw': response.body,
      };
    }
  } catch (e) {
    print('❌ Error during updateStatus: $e');
    return {'success': false, 'message': 'Error: $e'};
  }
}

}
