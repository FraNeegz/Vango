import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:vangowebsite/screens/Owner_Screen/cooperative_management_list.dart';

class OwnerGetCooperativesService {
  static const String _baseUrl =
      "https://vangoph.com/api"; // 👈 adjust to your server/domain

  /// Fetch all cooperatives (optional filter by terminalId)
  static Future<List<Cooperative>> fetchCooperatives({int? terminalId}) async {
    final query = terminalId != null && terminalId > 0
        ? "?terminalId=$terminalId"
        : "";

    final url = Uri.parse("$_baseUrl/get_cooperatives.php$query");

    try {
      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded["success"] == true && decoded["cooperatives"] != null) {
          final List list = decoded["cooperatives"];
          return list.map((json) => Cooperative.fromJson(json)).toList();
        } else {
          throw Exception(decoded["message"] ?? "Unknown server response");
        }
      } else {
        throw Exception("Server returned ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Failed to fetch cooperatives: $e");
    }
  }
}
