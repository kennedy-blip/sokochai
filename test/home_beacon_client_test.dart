import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sokochai/home_beacon/home_beacon_client.dart';

void main() {
  group('HomeBeaconClient', () {
    test('fetches the public announcement feed with house credentials', () async {
      late http.Request captured;
      final client = HomeBeaconClient(
        client: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode([
              {
                'id': 'announcement-1',
                'title': 'Collection update',
                'message': 'The buying center opens early.',
                'kind': 'notice',
              }
            ]),
            200,
          );
        }),
      );

      final announcements = await client.fetchAnnouncements();

      expect(announcements, hasLength(1));
      expect(announcements.first['title'], 'Collection update');
      expect(captured.method, 'POST');
      expect(
        captured.url.path,
        '/rest/v1/rpc/home_beacon_public_feed',
      );
      expect(captured.headers['apikey'], HomeBeaconClient.publishableKey);
      expect(
        jsonDecode(captured.body),
        {'p_project_id': HomeBeaconClient.projectId},
      );
      client.close();
    });

    test('reads house settings and feedback availability', () async {
      final client = HomeBeaconClient(
        client: MockClient((request) async {
          expect(
            request.url.path,
            '/rest/v1/rpc/home_beacon_public_config',
          );
          return http.Response(
            jsonEncode({
              'maintenance_mode': true,
              'maintenance_message': 'Short maintenance window',
              'feedback_enabled': true,
              'discoverable_count': 4,
            }),
            200,
          );
        }),
      );

      final config = await client.fetchConfig();

      expect(config['maintenance_mode'], isTrue);
      expect(config['feedback_enabled'], isTrue);
      client.close();
    });

    test('submits visitor feedback using the public RPC contract', () async {
      late Map<String, dynamic> submitted;
      final client = HomeBeaconClient(
        client: MockClient((request) async {
          expect(
            request.url.path,
            '/rest/v1/rpc/home_beacon_submit_feedback',
          );
          submitted = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('true', 200);
        }),
      );

      final accepted = await client.submitFeedback(
        category: 'idea',
        message: 'Add a grower collection calendar.',
        senderName: 'Buying Center Visitor',
      );

      expect(accepted, isTrue);
      expect(submitted['p_project_id'], HomeBeaconClient.projectId);
      expect(submitted['p_category'], 'idea');
      expect(submitted['p_sender_name'], 'Buying Center Visitor');
      expect(submitted['p_website'], '');
      client.close();
    });

    test('surfaces non-success HTTP responses', () async {
      final client = HomeBeaconClient(
        client: MockClient((_) async => http.Response('denied', 403)),
      );

      expect(
        client.fetchAnnouncements(),
        throwsA(isA<HomeBeaconException>()),
      );
      client.close();
    });
  });
}
