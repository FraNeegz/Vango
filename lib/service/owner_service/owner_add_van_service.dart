import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class OwnerAddVanService {
  static const String baseUrl = "https://vangoph.com/api";

  static Future<Map<String, dynamic>> addVan({
    required String plateNum,
    required String cooperative,
    required int quantity,
    required int terminalId,
    String status = "Active",
    String? orImagePath,
    String? crImagePath,
    Uint8List? orBytes,
    Uint8List? crBytes,
  }) async {
    final url = Uri.parse("$baseUrl/add_van.php");

    var request = http.MultipartRequest("POST", url)
      ..fields["plateNum"] = plateNum
      ..fields["cooperative"] = cooperative
      ..fields["quantity"] = quantity.toString()
      ..fields["terminalId"] = terminalId.toString()
      ..fields["status"] = status;

    if (kIsWeb) {
      // Web: send bytes
      if (orBytes != null) {
        request.files.add(http.MultipartFile.fromBytes(
          "ORNumImage", // 👈 match PHP key
          orBytes,
          filename: "or.jpg",
        ));
      }
      if (crBytes != null) {
        request.files.add(http.MultipartFile.fromBytes(
          "CRNumImage", // 👈 match PHP key
          crBytes,
          filename: "cr.jpg",
        ));
      }
    } else {
      // Mobile/Desktop: send file paths
      if (orImagePath != null) {
        request.files.add(await http.MultipartFile.fromPath(
          "ORNumImage", // 👈 match PHP key
          orImagePath,
        ));
      }
      if (crImagePath != null) {
        request.files.add(await http.MultipartFile.fromPath(
          "CRNumImage", // 👈 match PHP key
          crImagePath,
        ));
      }
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return {
        "success": false,
        "message": "Server returned ${response.statusCode}"
      };
    }
  }
}
