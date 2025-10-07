import 'dart:convert';
import 'package:http/http.dart' as http;

class ViewFaresService {
  static const String _base = 'https://vangoph.com/api';

  static Uri _u(String path, [Map<String, String>? qp]) {
    final base = _base.endsWith('/')
        ? _base.substring(0, _base.length - 1)
        : _base;
    final uri = Uri.parse('$base/$path');
    return qp == null ? uri : uri.replace(queryParameters: qp);
  }

  /// Get all terminals
  static Future<List<Map<String, dynamic>>> getTerminals() async {
    final url = _u('get_all_terminals.php');
    print("➡️ Fetching terminals: $url");

    final resp = await http.get(url, headers: const {'Accept': 'application/json'});
    print("⬅️ Status: ${resp.statusCode}");
    print("⬅️ Raw body: ${utf8.decode(resp.bodyBytes)}");

    if (resp.statusCode != 200) {
      throw Exception('HTTP ${resp.statusCode}');
    }

    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data is! Map || data['success'] != true) {
      throw Exception(
          data is Map ? (data['message'] ?? 'Failed to load terminals') : 'Bad response');
    }
    final List list = (data['terminal'] ?? data['data']) as List? ?? const [];
    return list.map<Map<String, dynamic>>(
        (e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// Get unique destinations
  static Future<List<String>> getDestinations(int terminalId) async {
    final url = _u('get_fares.php', {'terminalId': terminalId.toString()});
    print("➡️ Fetching destinations: $url");

    final resp = await http.get(url, headers: const {'Accept': 'application/json'});
    print("⬅️ Status: ${resp.statusCode}");
    print("⬅️ Raw body: ${utf8.decode(resp.bodyBytes)}");

    if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data is! Map || data['success'] != true) {
      throw Exception(
          data is Map ? (data['message'] ?? 'Failed to load destinations') : 'Bad response');
    }
    final List fares = (data['data'] ?? data['fares']) as List? ?? const [];
    final set = <String>{};
    for (final row in fares) {
      final dest = (row as Map)['destination']?.toString() ?? '';
      if (dest.isNotEmpty) set.add(dest);
    }
    final list = set.toList()..sort();
    return list;
  }

  /// Get fares for a terminal, optionally filtered by destination
  static Future<List<Map<String, dynamic>>> getFares(
      int terminalId, String? destination) async {
    final qp = <String, String>{'terminalId': terminalId.toString()};
    if (destination != null && destination.isNotEmpty) {
      qp['destination'] = destination;
    }

    final url = _u('get_fares.php', qp);
    print("➡️ Fetching fares: $url");

    final resp = await http.get(url, headers: const {'Accept': 'application/json'});
    print("⬅️ Status: ${resp.statusCode}");
    print("⬅️ Raw body: ${utf8.decode(resp.bodyBytes)}");

    if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data is! Map || data['success'] != true) {
      throw Exception(
          data is Map ? (data['message'] ?? 'Failed to load fares') : 'Bad response');
    }
    final List fares = (data['data'] ?? data['fares']) as List? ?? const [];
    return fares.map<Map<String, dynamic>>(
        (e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
