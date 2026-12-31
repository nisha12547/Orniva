import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';
import '../models/jewellery_category.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import 'orniva_info_card.dart';

/// Responsive grid displaying all 8 traditional jewellery categories.
class JewelleryCategoriesGrid extends StatelessWidget {
  const JewelleryCategoriesGrid({
    super.key,
    required this.onSelectCategory,
  });

  final ValueChanged<JewelleryCategory> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final categories = provider.jewelleryCategories;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isWide = AppSpacing.isWide(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isWide ? 4 : 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        mainAxisExtent: 108,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        final count = provider.piecesForCategory(category.id).length;

        return OrnivaInfoCard(
          onTap: () => onSelectCategory(category),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: category.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Icon(
                      category.icon,
                      size: 19,
                      color: category.accentColor,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                  Text(
                    AppFormatters.pluralize(count, 'piece'),
                    maxLines: 1,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
