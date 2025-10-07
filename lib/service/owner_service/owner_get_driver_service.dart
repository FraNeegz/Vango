import 'dart:convert';
import 'package:http/http.dart' as http;

class OwnerGetDriversService {
  static const String baseUrl = "https://vangoph.com/api/get_drivers.php"; // change for your server

  static Future<List<Map<String, dynamic>>> fetchDrivers(int terminalId) async {
    final url = Uri.parse("$baseUrl/owner_get_drivers.php?terminalId=$terminalId");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["success"] == true) {
          final drivers = data["drivers"];
          if (drivers is List) {
            return List<Map<String, dynamic>>.from(drivers);
          } else {
            print("⚠️ Unexpected drivers format: $drivers");
            return [];
          }
        } else {
          print("⚠️ API error: ${data["message"]}");
          return [];
        }
      } else {
        print("❌ Server error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("❌ Exception fetching drivers: $e");
      return [];
    }
  }
}
