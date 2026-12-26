import 'package:flutter/material.dart';
import 'package:livana/l10n/app_localizations.dart';
import 'package:livana/theme/app_theme.dart';
import 'package:livana/widgets/layout.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMobile = context.isMobile;

    final groups = <_ServiceGroup>[
      _ServiceGroup(
        title: l10n.serviceSoftwareDelivery,
        items: [
          l10n.serviceWeb,
          l10n.serviceMobile,
          l10n.serviceBackend,
          l10n.serviceGame,
        ],
      ),
      _ServiceGroup(
        title: l10n.serviceTeamAugmentation,
        items: [
          l10n.serviceTechLead,
          l10n.serviceFullstack,
          l10n.serviceQA,
          l10n.serviceUXUI,
        ],
      ),
      _ServiceGroup(
        title: l10n.serviceConsultant,
        items: [
          l10n.serviceTraining,
          l10n.serviceAdhocSupport,
          l10n.serviceOnDemand,
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeading(
          eyebrow: 'What we do',
          title: l10n.ourServices,
          lead: l10n.servicesDescription,
        ),
        SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xxl),
        const Hairline(),
        for (var i = 0; i < groups.length; i++)
          _ServiceRow(index: i + 1, group: groups[i]),
      ],
    );
  }
}

class _ServiceGroup {
  const _ServiceGroup({required this.title, required this.items});

  final String title;
  final List<String> items;
}

class _ServiceRow extends StatefulWidget {
  const _ServiceRow({required this.index, required this.group});

  final int index;
  final _ServiceGroup group;

  @override
  State<_ServiceRow> createState() => _ServiceRowState();
}

class _ServiceRowState extends State<_ServiceRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final isMobile = context.isMobile;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.hairline)),
        ),
        padding: EdgeInsets.symmetric(
          vertical: isMobile ? AppSpacing.lg + 4 : AppSpacing.xl - 8,
        ),
        child: Flex(
          direction: isMobile ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: isMobile ? null : 280,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 42,
                    child: Text(
                      widget.index.toString().padLeft(2, '0'),
                      style: textTheme.labelSmall?.copyWith(
                        color: _hovered ? palette.accent : palette.inkFaint,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.group.title,
                      style: textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
            ),
            if (isMobile) const SizedBox(height: AppSpacing.md),
            Expanded(
              flex: isMobile ? 0 : 1,
              child: Padding(
                padding: EdgeInsets.only(left: isMobile ? 42 : 0),
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: widget.group.items
                      .map((item) => _ServiceChip(label: item))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: palette.inkMuted,
            ),
      ),
    );
  }
}
