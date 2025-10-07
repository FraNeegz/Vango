import 'dart:convert';
import 'dart:io' show File; // mobile/desktop only
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class RegisterTerminalService {
  static const String apiUrl = "https://vangoph.com/api/register_terminal.php";

  static Future<Map<String, dynamic>> registerTerminal({
    required String terminalName,
    required String address,
    File? businessPermitFile, // mobile/desktop
    XFile? businessPermitWeb, // web
    required String username,
    required String password,
    required String firstname,
    required String middlename,
    required String lastname,
    required String gender,
    String? birthdate,
    String? ownerAddress,
    String? contactNumber,
    String? email,
    String? dateOfBusinessPermitRegistration,
  }) async {
    try {
      final request = http.MultipartRequest("POST", Uri.parse(apiUrl));

      // add fields
      request.fields['terminalName'] = terminalName;
      request.fields['address'] = address;
      request.fields['username'] = username;
      request.fields['password'] = password;
      request.fields['firstname'] = firstname;
      request.fields['middlename'] = middlename;
      request.fields['lastname'] = lastname;
      request.fields['gender'] = gender;

      if (birthdate != null && birthdate.isNotEmpty) {
        request.fields['birthdate'] = birthdate;
      }
      if (ownerAddress != null && ownerAddress.isNotEmpty) {
        request.fields['ownerAddress'] = ownerAddress;
      }
      if (contactNumber != null && contactNumber.isNotEmpty) {
        request.fields['contactNumber'] = contactNumber;
      }
      if (email != null && email.isNotEmpty) {
        request.fields['email'] = email;
      }
      if (dateOfBusinessPermitRegistration != null &&
          dateOfBusinessPermitRegistration.isNotEmpty) {
        request.fields['dateOfBusinessPermitRegistration'] =
            dateOfBusinessPermitRegistration;
      }

      // file upload
      if (kIsWeb && businessPermitWeb != null) {
        final Uint8List bytes = await businessPermitWeb.readAsBytes();
        request.files.add(http.MultipartFile.fromBytes(
          'businessPermit',
          bytes,
          filename: businessPermitWeb.name,
          contentType: MediaType('image', 'jpeg'),
        ));
      } else if (businessPermitFile != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'businessPermit',
          businessPermitFile.path,
        ));
      }

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode != 200) {
        return {
          "status": "error",
          "message": "Server error: ${response.statusCode}"
        };
      }

      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Error: $e"};
    }
  }
}
