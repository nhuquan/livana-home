import 'package:flutter/material.dart';
import 'package:livana/l10n/app_localizations.dart';
import 'package:livana/theme/app_theme.dart';
import 'package:livana/widgets/layout.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactFormScreen extends StatelessWidget {
  const ContactFormScreen({super.key});

  static const String _email = 'quan@livana.vn';
  static const String _phoneDisplay = '0981 682 904';
  static const String _phoneIntl = '84981682904';
  static const String _phoneLocal = '0981682904';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMobile = context.isMobile;

    final methods = <_ContactMethod>[
      _ContactMethod(
        icon: Icons.mail_outline_rounded,
        label: 'Email',
        value: _email,
        uri: Uri(scheme: 'mailto', path: _email),
      ),
      _ContactMethod(
        icon: Icons.phone_outlined,
        label: l10n.contactPhoneLabel,
        value: _phoneDisplay,
        uri: Uri(scheme: 'tel', path: '+$_phoneIntl'),
      ),
      _ContactMethod(
        icon: Icons.chat_bubble_outline_rounded,
        label: 'Zalo',
        value: _phoneDisplay,
        uri: Uri.parse('https://zalo.me/$_phoneLocal'),
        external: true,
      ),
      _ContactMethod(
        icon: Icons.sms_outlined,
        label: 'WhatsApp',
        value: _phoneDisplay,
        uri: Uri.parse('https://wa.me/$_phoneIntl'),
        external: true,
      ),
    ];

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
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Hairline(),
              for (final method in methods) _ContactRow(method: method),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactMethod {
  const _ContactMethod({
    required this.icon,
    required this.label,
    required this.value,
    required this.uri,
    this.external = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Uri uri;
  final bool external;
}

class _ContactRow extends StatefulWidget {
  const _ContactRow({required this.method});

  final _ContactMethod method;

  @override
  State<_ContactRow> createState() => _ContactRowState();
}

class _ContactRowState extends State<_ContactRow> {
  bool _hovered = false;

  Future<void> _open() async {
    final uri = widget.method.uri;
    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: widget.method.external
            ? LaunchMode.externalApplication
            : LaunchMode.platformDefault,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final method = widget.method;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _open,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          padding: EdgeInsets.symmetric(
            horizontal: _hovered ? AppSpacing.md : 0,
            vertical: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: _hovered ? palette.surfaceMuted : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border(
              bottom: BorderSide(
                color: _hovered ? Colors.transparent : palette.hairline,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                method.icon,
                size: 20,
                color: _hovered ? palette.accent : palette.inkMuted,
              ),
              const SizedBox(width: AppSpacing.md + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(method.label, style: textTheme.labelSmall),
                    const SizedBox(height: 3),
                    Text(
                      method.value,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSlide(
                duration: AppMotion.fast,
                curve: AppMotion.curve,
                offset: _hovered ? Offset.zero : const Offset(-0.25, 0),
                child: AnimatedOpacity(
                  duration: AppMotion.fast,
                  opacity: _hovered ? 1 : 0.35,
                  child: Icon(
                    method.external
                        ? Icons.arrow_outward_rounded
                        : Icons.arrow_forward_rounded,
                    size: 18,
                    color: _hovered ? palette.accent : palette.inkFaint,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
