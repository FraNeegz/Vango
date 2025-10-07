import 'dart:convert';
import 'package:http/http.dart' as http;

class Van {
  final int vanId;
  final String plateNum;
  final String orNum;
  final String crNum;
  final String cooperative;
  final int quantity;
  String status;
  final int terminalId;
  final String terminalName;

  Van({
    required this.vanId,
    required this.plateNum,
    required this.orNum,
    required this.crNum,
    required this.cooperative,
    required this.quantity,
    required this.status,
    required this.terminalId,
    required this.terminalName,
  });

  factory Van.fromJson(Map<String, dynamic> json) {
    return Van(
      vanId: int.parse(json['vanId'].toString()),
      plateNum: json['plateNum'] ?? '',
      orNum: json['ORNum'] ?? '',
      crNum: json['CRNum'] ?? '',
      cooperative: json['cooperative'] ?? '',
      quantity: int.tryParse(json['quantity'].toString()) ?? 0,
      status: json['status'] ?? '',
      terminalId: int.tryParse(json['terminalId'].toString()) ?? 0,
      terminalName: json['terminalName'] ?? '',
    );
  }
}

class OwnerGetVansService {
  // 🔧 Adjust to your hosting domain
  static const String _baseUrl = "https://vangoph.com/api/get_vans.php";

  static Future<List<Van>> fetchVans({int? terminalId}) async {
    try {
      final uri = terminalId != null && terminalId > 0
          ? Uri.parse("$_baseUrl?terminalId=$terminalId")
          : Uri.parse(_baseUrl);

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['vans'] != null) {
          final List vans = jsonData['vans'];
          return vans.map((v) => Van.fromJson(v)).toList();
        } else {
          return [];
        }
      } else {
        throw Exception("Failed to load vans. Status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching vans: $e");
    }
  }
}
