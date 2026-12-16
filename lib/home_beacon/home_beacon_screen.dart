import 'dart:async';

import 'package:flutter/material.dart';

import 'home_beacon_client.dart';

class HomeBeaconScreen extends StatefulWidget {
  const HomeBeaconScreen({super.key});

  @override
  State<HomeBeaconScreen> createState() => _HomeBeaconScreenState();
}

class _HomeBeaconScreenState extends State<HomeBeaconScreen> {
  final HomeBeaconClient _client = HomeBeaconClient();
  final _formKey = GlobalKey<FormState>();
  final _senderController = TextEditingController();
  final _messageController = TextEditingController();

  Timer? _refreshTimer;
  List<Map<String, dynamic>> _announcements = const [];
  Map<String, dynamic> _config = const {};
  bool _loading = true;
  bool _sending = false;
  String? _error;
  String _category = 'idea';

  bool get _feedbackEnabled => _config['feedback_enabled'] == true;
  bool get _maintenanceMode => _config['maintenance_mode'] == true;

  @override
  void initState() {
    super.initState();
    _refresh();
    _refreshTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _refresh(showLoader: false),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _senderController.dispose();
    _messageController.dispose();
    _client.close();
    super.dispose();
  }

  Future<void> _refresh({bool showLoader = true}) async {
    if (showLoader && mounted) setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _client.fetchAnnouncements(),
        _client.fetchConfig(),
      ]);
      if (!mounted) return;
      setState(() {
        _announcements = results[0] as List<Map<String, dynamic>>;
        _config = results[1] as Map<String, dynamic>;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _sendFeedback() async {
    if (!_feedbackEnabled || !_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      final accepted = await _client.submitFeedback(
        category: _category,
        message: _messageController.text.trim(),
        senderName: _senderController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accepted
                ? 'Thank you. Your feedback was sent.'
                : 'Feedback could not be accepted. Please try again later.',
          ),
        ),
      );
      if (accepted) {
        _messageController.clear();
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send feedback: $error')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const Text(
            'Home Beacon',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
          ),
          const Text(
            'Announcements, service notices and visitor feedback',
            style: TextStyle(color: Color(0xff85b39d), fontSize: 12),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: CircularProgressIndicator(),
              ),
            ),
          if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Home Beacon is temporarily unavailable',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(_error!),
                    TextButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          if (!_loading && _maintenanceMode)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.build_circle_outlined),
                        SizedBox(width: 8),
                        Text(
                          'Maintenance notice',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      (_config['maintenance_message'] as String?)?.trim().isNotEmpty ==
                              true
                          ? _config['maintenance_message'] as String
                          : 'This service is currently under maintenance.',
                    ),
                  ],
                ),
              ),
            ),
          if (!_loading) ...[
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'LATEST ANNOUNCEMENTS',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      color: Color(0xff59c99a),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh announcements',
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            if (_announcements.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('There are no active announcements right now.'),
                ),
              )
            else
              ..._announcements.map(_announcementCard),
            if (_feedbackEnabled) ...[
              const SizedBox(height: 12),
              const Text(
                'SEND FEEDBACK',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  color: Color(0xff59c99a),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Share an idea, report an issue or leave a comment.',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _senderController,
                          maxLength: 80,
                          decoration: const InputDecoration(
                            labelText: 'Your name or organization',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Please enter your name'
                                  : null,
                        ),
                        DropdownButtonFormField<String>(
                          value: _category,
                          decoration: const InputDecoration(
                            labelText: 'Feedback category',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'idea',
                              child: Text('Idea'),
                            ),
                            DropdownMenuItem(
                              value: 'issue',
                              child: Text('Issue'),
                            ),
                            DropdownMenuItem(
                              value: 'other',
                              child: Text('Other'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _category = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _messageController,
                          minLines: 3,
                          maxLines: 5,
                          maxLength: 1200,
                          decoration: const InputDecoration(
                            labelText: 'Your feedback',
                            alignLabelWithHint: true,
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Please enter your feedback'
                                  : null,
                        ),
                        FilledButton.icon(
                          onPressed: _sending ? null : _sendFeedback,
                          icon: _sending
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send),
                          label: Text(_sending ? 'Sending…' : 'Send feedback'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ] else
              const Card(
                child: ListTile(
                  leading: Icon(Icons.feedback_outlined),
                  title: Text('Feedback is currently closed'),
                  subtitle: Text(
                    'The Home Beacon house owner has not enabled visitor feedback.',
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _announcementCard(Map<String, dynamic> item) {
    final title = (item['title'] ?? 'Announcement').toString();
    final message = (item['message'] ?? '').toString();
    final kind = (item['kind'] ?? 'announcement').toString();
    final icon = kind.toLowerCase().contains('alert')
        ? Icons.warning_amber_rounded
        : kind.toLowerCase().contains('event')
            ? Icons.event_note
            : Icons.campaign_outlined;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xff59c99a)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(message),
                  const SizedBox(height: 6),
                  Text(
                    kind.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: Color(0xff85b39d),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
