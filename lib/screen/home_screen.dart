import 'package:flutter/material.dart';
import 'package:livana/l10n/app_localizations.dart';
import 'package:livana/screen/services_section.dart';
import 'package:livana/theme/app_theme.dart';
import 'package:livana/widgets/layout.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final isMobile = context.isMobile;
    final isDesktop = context.isDesktop;

    final paragraphs = l10n.homeValues
        .split('\n\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Livana Software'),
        SizedBox(height: isMobile ? AppSpacing.lg : AppSpacing.xl),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Text(
            l10n.homeSlogan,
            style: isMobile
                ? textTheme.displaySmall
                : isDesktop
                    ? textTheme.displayLarge
                    : textTheme.displayMedium,
          ),
        ),
        SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xxl),
        Container(
          constraints: const BoxConstraints(maxWidth: 660),
          padding: const EdgeInsets.only(left: AppSpacing.lg),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: palette.hairline, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < paragraphs.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.lg),
                Text(
                  paragraphs[i],
                  style: i == 0
                      ? textTheme.bodyLarge?.copyWith(
                          color: palette.ink,
                          fontSize: isMobile ? 18 : 20,
                          height: 1.7,
                        )
                      : textTheme.bodyLarge,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: isMobile ? AppSpacing.xxl : AppSpacing.xxxl),
        const Hairline(),
        SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xxl),
        const ServicesSection(),
        SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xxl),
        Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.lg,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(l10n.contactNumberSnackBar),
                      width: 420,
                    ),
                  );
              },
              child: Text(l10n.chatWithUs),
            ),
            QuietLink(
              label: l10n.workWithUs,
              icon: Icons.arrow_forward_rounded,
              onTap: () => Navigator.pushNamed(context, '/contact'),
            ),
          ],
        ),
      ],
    );
  }
}
