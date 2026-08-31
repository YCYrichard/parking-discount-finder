import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

/// Override at build time: flutter build web --dart-define=API_BASE=https://api.example.com
const apiBase = String.fromEnvironment('API_BASE', defaultValue: 'http://localhost:3000');

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

Future<dynamic> _get(String path, [Map<String, String>? query]) async {
  final uri = Uri.parse('$apiBase/api/v1$path').replace(queryParameters: query);

  final http.Response res;
  try {
    res = await http.get(uri).timeout(const Duration(seconds: 10));
  } catch (_) {
    throw ApiException("Couldn't reach the server. Is the API running?");
  }

  final body = jsonDecode(res.body) as Map<String, dynamic>;
  if (res.statusCode != 200) {
    throw ApiException(body['error'] as String? ?? 'Request failed (${res.statusCode})');
  }
  return body['data'];
}

class Api {
  static Future<List<Mall>> malls({String? query}) async {
    final data = await _get('/malls', {if (query != null && query.isNotEmpty) 'q': query});
    return (data as List).map((m) => Mall.fromJson(m as Map<String, dynamic>)).toList();
  }

  static Future<Mall> nearest(double lat, double lng) async {
    final data = await _get('/malls/nearest', {'lat': '$lat', 'lng': '$lng'});
    return Mall.fromJson(data['mall'] as Map<String, dynamic>);
  }

  static Future<MallPolicy> policy(int id, {String vehicle = 'car'}) async {
    final data = await _get('/malls/$id/policy', {'vehicle': vehicle});
    final policy = data['policy'] as Map<String, dynamic>?;
    return MallPolicy(
      Mall.fromJson(data['mall'] as Map<String, dynamic>),
      policy == null ? null : Policy.fromJson(policy),
      Payment.fromJson(data['online_payment'] as Map<String, dynamic>?),
    );
  }

  static Future<CalcResult> calculate(int id, num spend, {String vehicle = 'car'}) async {
    final data = await _get('/malls/$id/calculate', {'spend': '$spend', 'vehicle': vehicle});
    return CalcResult.fromJson(data as Map<String, dynamic>);
  }
}
