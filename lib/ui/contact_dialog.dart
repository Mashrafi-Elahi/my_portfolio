import 'package:flutter/material.dart';

import '../contact_form_service.dart';
import '../platform/open_link.dart';
import '../portfolio_data.dart';
import 'common.dart';
import 'tokens.dart';

Future<void> showContactForm(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierLabel: 'Close message form',
    builder: (BuildContext context) => const ContactFormDialog(),
  );
}

class ContactFormDialog extends StatefulWidget {
  const ContactFormDialog({this.service, super.key});

  final ContactFormService? service;

  @override
  State<ContactFormDialog> createState() => _ContactFormDialogState();
}

class _ContactFormDialogState extends State<ContactFormDialog> {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  late final ContactFormService _service =
      widget.service ?? ContactFormService();
  bool _sending = false;
  bool _sent = false;
  static DateTime? _lastSent;
  static const Duration cooldown = Duration(seconds: 60);
  String? _status;

  @override
  void dispose() {
    _emailController.dispose();
    _topicController.dispose();
    _detailsController.dispose();
    _service.close();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    if (email.length > 254 || !_email.hasMatch(email)) {
      return 'Enter a valid email, like you@example.com.';
    }
    return null;
  }

  String? _validateTopic(String? value) {
    final String topic = value?.trim() ?? '';
    if (topic.length < 3) return 'Add a short topic, at least 3 characters.';
    if (topic.length > 120) return 'Keep the topic under 120 characters.';
    return null;
  }

  String? _validateDetails(String? value) {
    final String details = value?.trim() ?? '';
    if (details.length < 20) {
      return 'Add a bit more detail, at least 20 characters.';
    }
    if (details.length > 2000) {
      return 'Keep the message under 2,000 characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_sending || !(_formKey.currentState?.validate() ?? false)) return;
    final DateTime? last = _lastSent;
    if (last != null && DateTime.now().difference(last) < cooldown) {
      setState(() {
        _sent = false;
        _status =
            'Your last message was sent. Wait a minute before sending another.';
      });
      return;
    }
    setState(() {
      _sending = true;
      _sent = false;
      _status = null;
    });

    final ContactFormResult result = await _service.send(
      senderEmail: _emailController.text,
      topic: _topicController.text,
      details: _detailsController.text,
    );
    if (!mounted) return;

    setState(() {
      _sending = false;
      _sent = result.sent;
      if (result.sent) _lastSent = DateTime.now();
      _status = result.message;
    });
    if (result.sent) {
      _formKey.currentState?.reset();
      _emailController.clear();
      _topicController.clear();
      _detailsController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final Size viewport = MediaQuery.sizeOf(context);
    final bool narrow = viewport.width < 640;

    return Dialog(
      key: const Key('contact-form-dialog'),
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.all(narrow ? 12 : 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 620,
          maxHeight: viewport.height * .92,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(narrow ? 22 : 36),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            'Contact me',
                            style: display(
                              size: narrow ? 32 : 42,
                              weight: 760,
                              width: 82,
                              color: p.ink,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close message form',
                        onPressed:
                            _sending ? null : () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: p.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  if (!_service.isConfigured) ...<Widget>[
                    Text(
                      'The message form opens soon. Until then, message me on LinkedIn.',
                      key: const Key('contact-closed'),
                      style: body(size: 17, color: p.ink),
                    ),
                    const SizedBox(height: 20),
                    ActionButton(
                      key: const Key('contact-linkedin'),
                      label: 'Message on LinkedIn',
                      icon: Icons.open_in_new_rounded,
                      onTap: () => openExternalLink(PortfolioData.linkedInUrl),
                    ),
                  ] else ...<Widget>[
                    TextFormField(
                      key: const Key('contact-topic'),
                      controller: _topicController,
                      enabled: !_sending,
                      textInputAction: TextInputAction.next,
                      validator: _validateTopic,
                      maxLength: 120,
                      style: body(size: 16, color: p.ink),
                      decoration: const InputDecoration(
                        labelText: 'Topic',
                        hintText: 'Internship, project, hackathon team',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('contact-details'),
                      controller: _detailsController,
                      enabled: !_sending,
                      keyboardType: TextInputType.multiline,
                      minLines: 5,
                      maxLines: 8,
                      maxLength: 2000,
                      validator: _validateDetails,
                      style: body(size: 16, color: p.ink),
                      decoration: const InputDecoration(
                        labelText: 'Message',
                        hintText: 'What are you building, and how can I help?',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('contact-email'),
                      controller: _emailController,
                      enabled: !_sending,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const <String>[AutofillHints.email],
                      maxLength: 254,
                      buildCounter: _noCounter,
                      validator: _validateEmail,
                      style: body(size: 16, color: p.ink),
                      decoration: const InputDecoration(
                        labelText: 'Your email, if you want a reply',
                        hintText: 'you@example.com',
                      ),
                    ),
                    if (_status != null) ...<Widget>[
                      const SizedBox(height: 8),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _status!,
                          key: const Key('contact-status'),
                          style: body(
                            size: 15,
                            weight: 650,
                            color: _sent
                                ? p.pass
                                : Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    ActionButton(
                      key: const Key('contact-submit'),
                      label: _sending
                          ? 'Sending'
                          : _sent
                              ? 'Message sent'
                              : 'Send message',
                      icon: _sent ? Icons.check_rounded : Icons.send_rounded,
                      onTap: _submit,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) =>
      null;
}
