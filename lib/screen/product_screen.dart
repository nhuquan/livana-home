import 'package:flutter/material.dart';
import 'package:livana/data/products.dart';
import 'package:livana/l10n/app_localizations.dart';
import 'package:livana/model/product.dart';
import 'package:livana/theme/app_theme.dart';
import 'package:livana/widgets/layout.dart';

class OurWorkScreen extends StatefulWidget {
  const OurWorkScreen({super.key});

  @override
  State<OurWorkScreen> createState() => _OurWorkScreenState();
}

class _OurWorkScreenState extends State<OurWorkScreen> {
  String _selectedCategory = 'app';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isMobile = context.isMobile;

    final filteredItems =
        allProducts.where((item) => item.type == _selectedCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeading(eyebrow: 'Selected work', title: l10n.ourWork),
        SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xl + 8),
        Row(
          children: [
            _CategoryTab(
              label: l10n.apps,
              selected: _selectedCategory == 'app',
              onTap: () => setState(() => _selectedCategory = 'app'),
            ),
            const SizedBox(width: AppSpacing.sm),
            _CategoryTab(
              label: l10n.games,
              selected: _selectedCategory == 'game',
              onTap: () => setState(() => _selectedCategory = 'game'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth < 560
                ? 2
                : constraints.maxWidth < 900
                    ? 3
                    : 4;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppSpacing.lg,
                mainAxisSpacing: AppSpacing.lg,
                childAspectRatio: 0.74,
              ),
              itemCount: filteredItems.length,
              itemBuilder: (context, index) =>
                  _WorkItemCard(product: filteredItems[index]),
            );
          },
        ),
        SizedBox(height: isMobile ? AppSpacing.xxl : AppSpacing.xxxl),
        const Hairline(),
        const SizedBox(height: AppSpacing.xl),
        Text(
          l10n.letsBuildSomething,
          style: isMobile ? textTheme.headlineSmall : textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/contact'),
          child: Text(l10n.contactUsButton),
        ),
      ],
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? palette.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? palette.ink : palette.hairline,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 14,
                  color: selected ? palette.background : palette.inkMuted,
                ),
          ),
        ),
      ),
    );
  }
}

class _WorkItemCard extends StatelessWidget {
  const _WorkItemCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return HoverScale(
      onTap: () => Navigator.pushNamed(context, '/products/${product.id}'),
      builder: (context, hovered) {
        return AnimatedContainer(
          duration: AppMotion.base,
          curve: AppMotion.curve,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: hovered ? palette.accent : palette.hairline,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 6,
                child: Container(
                  color: palette.surfaceMuted,
                  child: Image.asset(
                    product.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Icon(
                        Icons.image_outlined,
                        size: 28,
                        color: palette.inkFaint,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        style: textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs + 2),
                      Flexible(
                        child: Text(
                          product.description,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            height: 1.5,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
