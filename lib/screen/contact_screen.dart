import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:livana/l10n/app_localizations.dart';
import 'package:livana/theme/app_theme.dart';
import 'package:livana/widgets/layout.dart';

class ContactFormScreen extends StatefulWidget {
  const ContactFormScreen({super.key});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    final palette = context.palette;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          width: 420,
          backgroundColor: isError ? const Color(0xFFBE5A4A) : palette.ink,
        ),
      );
  }

  Future<void> _submitForm() async {
    final l10n = AppLocalizations.of(context);

    if (_isSubmitting) {
      _showMessage(l10n.submissionInProgress);
      return;
    }

    if (!_formKey.currentState!.validate()) {
      _showMessage(l10n.formError, isError: true);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      const String formEndpoint = 'https://formspree.io/f/mrebjljk';
      final response = await http.post(
        Uri.parse(formEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name':
              '${_lastNameController.text} ${_firstNameController.text}'.trim(),
          'email': _emailController.text,
          'subject': _subjectController.text,
          'message': _messageController.text,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to send message');
      }

      if (!mounted) return;
      _showMessage(l10n.successMessage);
      _formKey.currentState!.reset();
      _firstNameController.clear();
      _lastNameController.clear();
      _emailController.clear();
      _subjectController.clear();
      _messageController.clear();
    } catch (_) {
      if (!mounted) return;
      _showMessage(l10n.errorMessage, isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMobile = context.isMobile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeading(
          eyebrow: 'Say hello',
          title: l10n.workWithUs,
          lead: l10n.contactFormDescription,
        ),
        SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xxl),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FormField(
                  label: l10n.nameRequired,
                  controller: _lastNameController,
                  hint: l10n.yourName,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.enterNameError
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg + 4),
                _FormField(
                  label: l10n.emailRequired,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.enterEmailError;
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return l10n.enterValidEmailError;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg + 4),
                _FormField(
                  label: l10n.messageRequired,
                  controller: _messageController,
                  maxLines: 6,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.enterMessageError
                      : null,
                ),
                const SizedBox(height: AppSpacing.xl),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  child: _isSubmitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            valueColor: AlwaysStoppedAnimation(
                              context.palette.background,
                            ),
                          ),
                        )
                      : Text(l10n.submitButton),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? Function(String?)? validator;
  final int maxLines;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm + 2),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          keyboardType: keyboardType,
          cursorColor: context.palette.accent,
          style: textTheme.bodyMedium?.copyWith(color: context.palette.ink),
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}
