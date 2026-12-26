import 'package:flutter/material.dart';
import 'package:livana/model/product.dart';
import 'package:livana/theme/app_theme.dart';
import 'package:livana/widgets/layout.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final Product product;

  const PrivacyPolicyScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final isMobile = context.isMobile;

    final sections = <_PolicySection>[
      _PolicySection(
        title: 'Information We Collect',
        body:
            'Since ${product.title} is an advice generator app, we do not collect any personal data or information from you.',
      ),
      const _PolicySection(
        title: 'Data Usage',
        body:
            "As mentioned above, we do not collect or store any personal data. Since the app doesn't have any input field to collect data from user, meaning all your data remain on your device, and no information is transmitted to us or any third-party service.",
      ),
      _PolicySection(
        title: 'Third-Party Services',
        body:
            '${product.title} does not use any third-party services, analytics, or advertising networks that would collect data from your device.',
      ),
      _PolicySection(
        title: 'Security',
        body:
            'Since ${product.title} does not collect any personal data, there is no risk of your personal information being compromised. Your device is responsible for ensuring the security of your stored data.',
      ),
      const _PolicySection(
        title: 'Changes to This Privacy Policy',
        body:
            'We may update our privacy policy from time to time. Any changes will be reflected in this document. It is recommended that you check this page periodically for any updates. If we make significant changes to this policy, we will notify you in the app.',
      ),
      const _PolicySection(
        title: 'Contact Us',
        body:
            'If you have any questions or concerns about this privacy policy, feel free to contact us at:\n\nEmail: daniel@livana.dev\nAddress: Thôn 4, Xã Thi Sơn, Huyện Kim Bảng, Tỉnh Hà Nam, Việt Nam',
      ),
    ];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 20),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text('Privacy Policy', style: textTheme.titleMedium),
        shape: Border(bottom: BorderSide(color: palette.hairline)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xxl),
            ContentShell(
              maxWidth: 680,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Eyebrow('Last updated 30 December 2025'),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    product.title,
                    style: isMobile
                        ? textTheme.displaySmall
                        : textTheme.displayMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'At LIVANA COMPANY LIMITED, we take your privacy seriously. This privacy policy outlines how we collect, use, and protect your personal information when you use ${product.title}.',
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const Hairline(),
                  for (var i = 0; i < sections.length; i++)
                    _PolicyBlock(index: i + 1, section: sections[i]),
                  const SizedBox(height: AppSpacing.xl),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: palette.accentSoft,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(
                      'By using ${product.title}, you agree to this privacy policy and the terms outlined here.',
                      style: textTheme.bodyMedium?.copyWith(color: palette.ink),
                    ),
                  ),
                  SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xxl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicySection {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;
}

class _PolicyBlock extends StatelessWidget {
  const _PolicyBlock({required this.index, required this.section});

  final int index;
  final _PolicySection section;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.hairline)),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg + 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 42,
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: textTheme.labelSmall,
                ),
              ),
              Expanded(
                child: Text(section.title, style: textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Padding(
            padding: const EdgeInsets.only(left: 42),
            child: Text(section.body, style: textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
