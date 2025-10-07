import 'dart:convert';
import 'package:http/http.dart' as http;

class Dispatcher {
  final int dispatcherId;
  final String username;
  final String firstname;
  final String? middlename;
  final String lastname;
  final String? gender;
  final String? birthdate;
  final String? address;
  final String? contactNumber;
  final String? email;
  final String role;
  String status;
  final int? terminalId;
  final String? terminal;

  Dispatcher({
    required this.dispatcherId,
    required this.username,
    required this.firstname,
    this.middlename,
    required this.lastname,
    this.gender,
    this.birthdate,
    this.address,
    this.contactNumber,
    this.email,
    required this.role,
    required this.status,
    this.terminalId,
    this.terminal,
  });

  factory Dispatcher.fromJson(Map<String, dynamic> json) {
    return Dispatcher(
      dispatcherId: int.parse(json['dispatcherId'].toString()),
      username: json['username'] ?? '',
      firstname: json['firstname'] ?? '',
      middlename: json['middlename'],
      lastname: json['lastname'] ?? '',
      gender: json['gender'],
      birthdate: json['birthdate'],
      address: json['address'],
      contactNumber: json['contactNumber'],
      email: json['email'],
      role: json['role'] ?? '',
      status: json['status'] ?? '',
      terminalId: json['terminalId'] != null
          ? int.tryParse(json['terminalId'].toString())
          : null,
      terminal: json['terminal'],
    );
  }
}

class OwnerGetDispatchersService {
  // 🔧 Adjust to your actual backend API path
  static const String _baseUrl =
      "https:vangoph.com/api/get_dispatchers.php";

  static Future<List<Dispatcher>> fetchDispatchers() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['dispatchers'] != null) {
          final List dispatchers = jsonData['dispatchers'];
          return dispatchers.map((d) => Dispatcher.fromJson(d)).toList();
        } else {
          return [];
        }
      } else {
        throw Exception(
            "Failed to load dispatchers. Status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching dispatchers: $e");
    }
  }
}
