import 'dart:convert';

import 'package:http/http.dart' as http;

class ContactFormResult {
  const ContactFormResult({
    required this.sent,
    required this.message,
  });

  final bool sent;
  final String message;
}

class ContactFormService {
  ContactFormService({
    http.Client? client,
    String? accessKey,
    String? endpoint,
  })  : _client = client ?? http.Client(),
        _accessKey = accessKey ?? _defaultAccessKey,
        _endpoint = endpoint ?? _defaultEndpoint;

  static const String _defaultAccessKey =
      String.fromEnvironment('WEB3FORMS_ACCESS_KEY');
  static const String _web3FormsEndpoint = 'https://api.web3forms.com/submit';
  static const String _defaultEndpoint = String.fromEnvironment(
    'CONTACT_FORM_ENDPOINT',
    defaultValue: _web3FormsEndpoint,
  );

  final http.Client _client;
  final String _accessKey;
  final String _endpoint;

  bool get isConfigured =>
      _accessKey.isNotEmpty || _endpoint != _web3FormsEndpoint;

  Future<ContactFormResult> send({
    required String senderEmail,
    required String topic,
    required String details,
  }) async {
    if (!isConfigured) {
      return const ContactFormResult(
        sent: false,
        message:
            'Messages are not switched on yet. Please reach me on LinkedIn for now.',
      );
    }

    try {
      final http.Response response = await _client
          .post(
            Uri.parse(_endpoint),
            headers: const <String, String>{
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              if (_accessKey.isNotEmpty) 'access_key': _accessKey,
              if (senderEmail.trim().isNotEmpty) 'email': senderEmail.trim(),
              'subject': '[Portfolio] ${topic.trim()}',
              'message': details.trim(),
              'from_name': 'Mashrafi Elahi Portfolio',
              'botcheck': '',
            }),
          )
          .timeout(const Duration(seconds: 15));

      final Object? decoded = jsonDecode(response.body);
      final Map<String, dynamic>? body =
          decoded is Map<String, dynamic> ? decoded : null;
      final bool accepted =
          response.statusCode == 200 && body?['success'] == true;
      if (accepted) {
        return const ContactFormResult(
          sent: true,
          message: 'Message sent. I will get back to you soon.',
        );
      }

      return ContactFormResult(
        sent: false,
        message: body?['message']?.toString() ??
            'The message could not be sent. Please try again.',
      );
    } on Object {
      return const ContactFormResult(
        sent: false,
        message:
            'The message could not be sent. Check your connection and retry.',
      );
    }
  }

  void close() => _client.close();
}
