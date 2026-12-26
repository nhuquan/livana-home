import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ContentShell extends StatelessWidget {
  const ContentShell({
    super.key,
    required this.child,
    this.maxWidth = 1040,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width < AppBreakpoints.mobile
        ? AppSpacing.lg
        : width < AppBreakpoints.tablet
            ? AppSpacing.xl
            : AppSpacing.xxl;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth + horizontal * 2),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: child,
        ),
      ),
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 1,
          color: palette.accent,
          margin: const EdgeInsets.only(right: AppSpacing.sm + 2),
        ),
        Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    this.eyebrow,
    this.lead,
  });

  final String title;
  final String? eyebrow;
  final String? lead;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isMobile = context.isMobile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Eyebrow(eyebrow!),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text(
          title,
          style: isMobile ? textTheme.displaySmall : textTheme.displayMedium,
        ),
        if (lead != null) ...[
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(lead!, style: textTheme.bodyLarge),
          ),
        ],
      ],
    );
  }
}

class Hairline extends StatelessWidget {
  const Hairline({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: context.palette.hairline);
  }
}

class HoverScale extends StatefulWidget {
  const HoverScale({
    super.key,
    required this.builder,
    this.onTap,
  });

  final Widget Function(BuildContext context, bool hovered) builder;
  final VoidCallback? onTap;

  @override
  State<HoverScale> createState() => _HoverScaleState();
}

class _HoverScaleState extends State<HoverScale> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedSlide(
          duration: AppMotion.base,
          curve: AppMotion.curve,
          offset: _hovered ? const Offset(0, -0.012) : Offset.zero,
          child: widget.builder(context, _hovered),
        ),
      ),
    );
  }
}

class QuietLink extends StatefulWidget {
  const QuietLink({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  State<QuietLink> createState() => _QuietLinkState();
}

class _QuietLinkState extends State<QuietLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = _hovered ? palette.accent : palette.inkMuted;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: color),
                ),
                if (widget.icon != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Icon(widget.icon, size: 16, color: color),
                ],
              ],
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.curve,
              height: 1,
              width: _hovered ? 999 : 0,
              constraints: const BoxConstraints(maxWidth: 240),
              color: palette.accent,
            ),
          ],
        ),
      ),
    );
  }
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final labelStyle =
        textTheme.bodyMedium?.copyWith(fontSize: 13, color: palette.inkFaint);

    return Column(
      children: [
        const Hairline(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg + 4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < AppBreakpoints.mobile;
              final items = [
                Text('Livana Company Limited', style: labelStyle),
                Text('Crafted in Vietnam', style: labelStyle),
              ];

              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    items[0],
                    const SizedBox(height: AppSpacing.sm),
                    items[1],
                  ],
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: items,
              );
            },
          ),
        ),
      ],
    );
  }
}
