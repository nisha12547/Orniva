import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../providers/orniva_provider.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_empty_state.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';

class DesignScreen extends StatelessWidget {
  const DesignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final inspirationPieces = provider.featuredPieces.take(6).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Design Studio')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OrnivaEmptyState(
                icon: Icons.auto_awesome_outlined,
                title: 'Create custom jewellery concepts',
                message: 'Combine traditional metals, gemstones, craft styles, and motifs.',
              ),
              const SizedBox(height: AppSpacing.md),
              const OrnivaSectionHeader(title: 'Heritage Design References'),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 158,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: inspirationPieces.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final piece = inspirationPieces[index];
                    return SizedBox(
                      width: 146,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            JewelleryPhoto(piece: piece, fallbackIconSize: 24),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.72),
                                  ],
                                  begin: Alignment.center,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                            Positioned(
                              left: AppSpacing.sm,
                              right: AppSpacing.sm,
                              bottom: AppSpacing.sm,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    piece.category.toUpperCase(),
                                    style: const TextStyle(
                                      color: AppColors.goldSoft,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  Text(
                                    piece.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
