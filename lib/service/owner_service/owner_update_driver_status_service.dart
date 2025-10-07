import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerUpdateDriverStatusService {
  // Base URL: use your emulator/local IP or hosting domain
  static const String _url = "https://vangoph.com/api/toggle_driver_status.php";
  // For real devices or web, replace with your server IP or domain
  // e.g. 'https://vangoapp.site/api/owner_update_driver_status.php';

  /// Updates driver status (Active / Inactive)
  static Future<Map<String, dynamic>> updateDriverStatus({
    required int driverId,
    required String status,
  }) async {
    try {
      final uri = Uri.parse(_url);

      // POST body in JSON format
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'driverId': driverId,
          'status': status,
        }),
      );

      // Try to parse server response
      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        return {
          'success': data['success'] ?? false,
          'message': data['message'] ?? 'Unknown server response',
        };
      } else {
        return {
          'success': false,
          'message': data['error'] ?? 'Server error: ${res.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Request failed: $e',
      };
    }
  }
}
