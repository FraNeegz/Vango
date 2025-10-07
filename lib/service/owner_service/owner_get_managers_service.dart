import 'dart:convert';
import 'package:http/http.dart' as http;

class Manager {
  final int managerId;
  final String username;
  final String role;
  final String firstname;
  final String? middlename;
  final String lastname;
  final String? gender;
  final String? birthdate;
  final String? address;
  final String? contactNumber;
  final String? email;
  final int? terminalId;
  final String? terminal;
  String status;

  Manager({
    required this.managerId,
    required this.username,
    required this.role,
    required this.firstname,
    this.middlename,
    required this.lastname,
    this.gender,
    this.birthdate,
    this.address,
    this.contactNumber,
    this.email,
    this.terminalId,
    this.terminal,
    required this.status,
  });

  factory Manager.fromJson(Map<String, dynamic> json) {
    return Manager(
      managerId: int.parse(json['managerId'].toString()),
      username: json['username'] ?? '',
      role: json['role'] ?? '',
      firstname: json['firstname'] ?? '',
      middlename: json['middlename'],
      lastname: json['lastname'] ?? '',
      gender: json['gender'],
      birthdate: json['birthdate'],
      address: json['address'],
      contactNumber: json['contactNumber'],
      email: json['email'],
      terminalId: json['terminalId'] != null ? int.tryParse(json['terminalId'].toString()) : null,
      terminal: json['terminal'],
      status: json['status'] ?? '',
    );
  }
}

class OwnerGetManagersService {
  // 🔧 Adjust this to your actual backend path
  static const String _baseUrl = "https://vangoph.com/api/get_managers.php";

  static Future<List<Manager>> fetchManagers() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['managers'] != null) {
          final List managers = jsonData['managers'];
          return managers.map((m) => Manager.fromJson(m)).toList();
        } else {
          return [];
        }
      } else {
        throw Exception("Failed to load managers. Status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching managers: $e");
    }
  }
}
