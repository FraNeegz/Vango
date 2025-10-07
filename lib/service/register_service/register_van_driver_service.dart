import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class RegisterDriverVanService {
  final String baseUrl = "https://vangoph.com/api"; // ✅ your hosted API

  /// Register driver and van with images
  Future<Map<String, dynamic>> registerDriverVan({
    required Map<String, String> fields,
    required Map<String, File> files,
  }) async {
    final url = Uri.parse("$baseUrl/submit_membership_request.php"); // ✅ correct script
    final request = http.MultipartRequest("POST", url);

    // Add text fields
    fields.forEach((key, value) {
      request.fields[key] = value;
    });

    // Add file uploads
    for (final entry in files.entries) {
      final file =
          await http.MultipartFile.fromPath(entry.key, entry.value.path);
      request.files.add(file);
    }

    try {
      final response = await request.send();
      final body = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        try {
          final data = json.decode(body);
          print("🔵 Server response: $data"); // Debug log
          return data; // return full map {success, message, id}
        } catch (e) {
          print("❌ JSON decode failed. Raw body: $body");
          throw Exception("Invalid response format from server.");
        }
      } else {
        throw Exception("HTTP error ${response.statusCode}: $body");
      }
    } catch (e) {
      throw Exception("Error registering driver & van: $e");
    }
  }
}
