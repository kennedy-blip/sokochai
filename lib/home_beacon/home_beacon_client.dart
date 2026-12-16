import 'dart:convert';

import 'package:http/http.dart' as http;

/// Public, house-scoped Home Beacon REST integration.
///
/// The publishable key is intended for client applications. Never replace it
/// with a Supabase service_role key.
class HomeBeaconClient {
  HomeBeaconClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  static const String projectId = 'ae1cb42d-d04f-462c-9c76-9ace7ac6e15a';
  static const String supabaseUrl = 'https://suaukmetnxjciwmejofj.supabase.co';
  static const String publishableKey =
      'sb_publishable_nHxMdQ3LWqSOVOjxZHDWhQ_T8f0uZO-';

  final http.Client _client;
  final Duration timeout;

  Uri _rpcUri(String functionName) =>
      Uri.parse('$supabaseUrl/rest/v1/rpc/$functionName');

  Future<dynamic> _post(String functionName, Map<String, dynamic> body) async {
    final response = await _client
        .post(
          _rpcUri(functionName),
          headers: {
            'apikey': publishableKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HomeBeaconException(
        'Home Beacon request failed (${response.statusCode}).',
      );
    }

    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  Future<List<Map<String, dynamic>>> fetchAnnouncements() async {
    final result = await _post('home_beacon_public_feed', {
      'p_project_id': projectId,
    });
    if (result is! List) return const [];
    return result
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> fetchConfig() async {
    final result = await _post('home_beacon_public_config', {
      'p_project_id': projectId,
    });
    if (result is Map) return Map<String, dynamic>.from(result);
    return const {
      'maintenance_mode': false,
      'maintenance_message': '',
      'feedback_enabled': false,
      'discoverable_count': 0,
    };
  }

  Future<bool> submitFeedback({
    required String category,
    required String message,
    required String senderName,
  }) async {
    final result = await _post('home_beacon_submit_feedback', {
      'p_project_id': projectId,
      'p_category': category,
      'p_message': message,
      'p_sender_name': senderName,
      'p_website': '',
    });
    return result == true;
  }

  void close() => _client.close();
}

class HomeBeaconException implements Exception {
  const HomeBeaconException(this.message);
  final String message;

  @override
  String toString() => message;
}
