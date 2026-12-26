import 'package:flutter/material.dart';
import 'package:livana/model/product.dart';
import 'package:livana/theme/app_theme.dart';
import 'package:livana/widgets/layout.dart';
import 'package:url_launcher/url_launcher.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _screenshotController = PageController();
  int _currentScreenshot = 0;

  @override
  void dispose() {
    _screenshotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 20),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          widget.product.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        shape: Border(bottom: BorderSide(color: palette.hairline)),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth > 900
            ? _buildWideLayout(context, constraints)
            : _buildNarrowLayout(context),
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context, BoxConstraints constraints) {
    final palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: constraints.maxWidth * 0.5,
          child: _ScreenshotCarousel(
            screenshots: widget.product.screenshots,
            controller: _screenshotController,
            currentIndex: _currentScreenshot,
            onPageChanged: (i) => setState(() => _currentScreenshot = i),
            vertical: true,
          ),
        ),
        Container(width: 1, color: palette.hairline),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              AppSpacing.xl,
              AppSpacing.xxl,
              AppSpacing.xxl,
            ),
            child: _DetailsPanel(product: widget.product),
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.lg,
              0,
            ),
            child: _DetailsPanel(product: widget.product),
          ),
          if (widget.product.screenshots.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Eyebrow('Screenshots'),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 380,
              child: _ScreenshotCarousel(
                screenshots: widget.product.screenshots,
                controller: _screenshotController,
                currentIndex: _currentScreenshot,
                onPageChanged: (i) => setState(() => _currentScreenshot = i),
                vertical: false,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _ScreenshotCarousel extends StatelessWidget {
  final List<String> screenshots;
  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final bool vertical;

  const _ScreenshotCarousel({
    required this.screenshots,
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
    required this.vertical,
  });

  @override
  Widget build(BuildContext context) {
    final hasScreenshots = screenshots.isNotEmpty;

    return vertical
        ? _buildVerticalLayout(context, hasScreenshots)
        : _buildHorizontalLayout(context, hasScreenshots);
  }

  Widget _buildVerticalLayout(BuildContext context, bool hasScreenshots) {
    final palette = context.palette;

    return Container(
      color: palette.surfaceMuted,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: !hasScreenshots
                    ? const _PlaceholderSlide()
                    : PageView.builder(
                        controller: controller,
                        onPageChanged: onPageChanged,
                        itemCount: screenshots.length,
                        itemBuilder: (context, i) =>
                            _ScreenshotSlide(path: screenshots[i]),
                      ),
              ),
            ),
          ),
          if (hasScreenshots && screenshots.length > 1)
            Container(
              width: 92,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xl,
                horizontal: AppSpacing.sm,
              ),
              child: ListView.builder(
                itemCount: screenshots.length,
                itemBuilder: (context, i) {
                  final active = i == currentIndex;

                  return GestureDetector(
                    onTap: () => controller.animateToPage(
                      i,
                      duration: AppMotion.base,
                      curve: AppMotion.curve,
                    ),
                    child: AnimatedOpacity(
                      duration: AppMotion.fast,
                      opacity: active ? 1 : 0.45,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppRadius.sm + 2),
                          border: Border.all(
                            color: active ? palette.accent : palette.hairline,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: AspectRatio(
                          aspectRatio: 9 / 16,
                          child: _ScreenshotSlide(path: screenshots[i]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHorizontalLayout(BuildContext context, bool hasScreenshots) {
    final palette = context.palette;

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: controller,
            onPageChanged: onPageChanged,
            itemCount: hasScreenshots ? screenshots.length : 1,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: !hasScreenshots
                    ? const _PlaceholderSlide()
                    : _ScreenshotSlide(path: screenshots[i]),
              ),
            ),
          ),
        ),
        if (hasScreenshots && screenshots.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(screenshots.length, (i) {
              final active = i == currentIndex;

              return GestureDetector(
                onTap: () => controller.animateToPage(
                  i,
                  duration: AppMotion.base,
                  curve: AppMotion.curve,
                ),
                child: AnimatedContainer(
                  duration: AppMotion.base,
                  curve: AppMotion.curve,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? palette.accent : palette.hairline,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _ScreenshotSlide extends StatelessWidget {
  final String path;

  const _ScreenshotSlide({required this.path});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const _PlaceholderSlide(),
    );
  }
}

class _PlaceholderSlide extends StatelessWidget {
  const _PlaceholderSlide();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      color: palette.surface,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 32,
          color: palette.inkFaint,
        ),
      ),
    );
  }
}

class _DetailsPanel extends StatefulWidget {
  final Product product;

  const _DetailsPanel({required this.product});

  @override
  State<_DetailsPanel> createState() => _DetailsPanelState();
}

class _DetailsPanelState extends State<_DetailsPanel> {
  bool _showVietnamese = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final product = widget.product;
    final hasVi = product.descriptionVi != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: palette.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: palette.hairline),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                product.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.apps_rounded,
                  size: 28,
                  color: palette.inkFaint,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title, style: textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accentSoft,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      product.type == 'game' ? 'Game' : 'App',
                      style: textTheme.labelSmall?.copyWith(
                        color: palette.accent,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        if (hasVi) ...[
          Row(
            children: [
              _LanguagePill(
                label: 'English',
                selected: !_showVietnamese,
                onTap: () => setState(() => _showVietnamese = false),
              ),
              const SizedBox(width: AppSpacing.sm),
              _LanguagePill(
                label: 'Tiếng Việt',
                selected: _showVietnamese,
                onTap: () => setState(() => _showVietnamese = true),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        AnimatedSwitcher(
          duration: AppMotion.fast,
          child: Text(
            _showVietnamese && hasVi
                ? product.descriptionVi!
                : product.description,
            key: ValueKey(_showVietnamese),
            style: textTheme.bodyLarge?.copyWith(fontSize: 16),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const Hairline(),
        const SizedBox(height: AppSpacing.xl),
        const Eyebrow('Download'),
        const SizedBox(height: AppSpacing.md + 2),
        Wrap(
          spacing: AppSpacing.md - 4,
          runSpacing: AppSpacing.md - 4,
          children: [
            if (product.iosUrl != null)
              _StoreButton(
                icon: Icons.apple,
                label: 'App Store',
                url: product.iosUrl!,
              ),
            if (product.androidUrl != null)
              _StoreButton(
                icon: Icons.android,
                label: 'Google Play',
                url: product.androidUrl!,
              ),
            if (product.url != null)
              _StoreButton(
                icon: Icons.language_rounded,
                label: 'Web App',
                url: product.url!,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        QuietLink(
          label: 'Privacy Policy',
          icon: Icons.arrow_outward_rounded,
          onTap: () =>
              Navigator.pushNamed(context, '/products/${product.id}/privacy'),
        ),
      ],
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? palette.surfaceMuted : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? palette.hairline : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  color: selected ? palette.ink : palette.inkFaint,
                ),
          ),
        ),
      ),
    );
  }
}

class _StoreButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final String url;

  const _StoreButton({
    required this.icon,
    required this.label,
    required this.url,
  });

  @override
  State<_StoreButton> createState() => _StoreButtonState();
}

class _StoreButtonState extends State<_StoreButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = _hovered ? palette.background : palette.ink;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () async {
          final uri = Uri.parse(widget.url);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        },
        child: AnimatedContainer(
          duration: AppMotion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            color: _hovered ? palette.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: _hovered ? palette.ink : palette.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 18, color: foreground),
              const SizedBox(width: AppSpacing.sm + 2),
              Text(
                widget.label,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontSize: 14, color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
