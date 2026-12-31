import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/jewellery_options.dart';
import '../models/jewellery_design.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/design_export_sheet.dart';
import '../widgets/orniva_empty_state.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_page_container.dart';
import 'design_screen.dart';

/// Dedicated My Designs screen to view, reopen, edit, duplicate, and delete
/// locally saved custom jewellery designs (SQLite offline storage).
class MyDesignsScreen extends StatelessWidget {
  const MyDesignsScreen({super.key});

  JewelleryOption _metalById(String id) => JewelleryOptions.metals.firstWhere(
        (m) => m.id == id,
        orElse: () => JewelleryOptions.metals.first,
      );

  JewelleryOption _gemById(String id) => JewelleryOptions.gemstones.firstWhere(
        (g) => g.id == id,
        orElse: () => JewelleryOptions.gemstones.first,
      );

  JewelleryOption _beadById(String id) => JewelleryOptions.beads.firstWhere(
        (b) => b.id == id,
        orElse: () => JewelleryOptions.beads.first,
      );

  Future<void> _confirmDelete(
    BuildContext context,
    OrnivaProvider provider,
    JewelleryDesign design,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete design?'),
          content: Text(
            'Remove "${design.name}" permanently from your local device?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await provider.deleteDesign(design.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Deleted "${design.name}"')));
    }
  }

  void _openEditor(BuildContext context, JewelleryDesign? design) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DesignScreen(editingDesign: design),
      ),
    );
  }

  Future<void> _duplicate(
    BuildContext context,
    OrnivaProvider provider,
    JewelleryDesign design,
  ) async {
    final copy = await provider.duplicateDesign(design);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Duplicated as "${copy.name}"')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final designs = provider.designs;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('My Designs (${designs.length})'),
        actions: [
          IconButton(
            tooltip: 'New design',
            onPressed: () => _openEditor(context, null),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: designs.isEmpty
          ? OrnivaPageContainer(
              child: OrnivaEmptyState(
                icon: Icons.auto_awesome_outlined,
                title: 'No saved designs yet',
                message:
                    'Create and save custom traditional jewellery concepts offline in the Design Studio.',
                actionLabel: 'Create Design',
                onAction: () => _openEditor(context, null),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
              child: OrnivaPageContainer(
                child: Column(
                  children: designs.map((design) {
                    final metal = _metalById(design.metalId);
                    final gem = _gemById(design.gemstoneId);
                    final bead = _beadById(design.beadId);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: OrnivaInfoCard(
                        onTap: () => _openEditor(context, design),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                    gradient: const RadialGradient(
                                      colors: [Color(0xFF4B1420), Color(0xFF1A080C)],
                                    ),
                                    border: Border.all(
                                      color: metal.swatch.withValues(alpha: 0.8),
                                      width: 1.8,
                                    ),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Icon(
                                        Icons.diamond_outlined,
                                        color: metal.swatch,
                                        size: 26,
                                      ),
                                      Positioned(
                                        right: 6,
                                        bottom: 6,
                                        child: Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: gem.swatch,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white70,
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(design.name, style: textTheme.titleMedium),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${design.pieceType} • ${design.craftStyle} • ${design.motif}',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colors.secondary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        'Updated ${AppFormatters.shortDate(design.updatedAt)}',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                _SpecChip(label: metal.label, color: metal.swatch),
                                _SpecChip(label: gem.label, color: gem.swatch),
                                _SpecChip(label: bead.label, color: bead.swatch),
                                Chip(
                                  label: Text(design.pendant),
                                  visualDensity: VisualDensity.compact,
                                ),
                                Chip(
                                  label: Text(design.pattern),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            if (design.decorations.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Decor: ${design.decorations.join(', ')}',
                                style: textTheme.bodySmall,
                              ),
                            ],
                            if (design.notes.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                design.notes,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                            const Divider(height: AppSpacing.xl),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _openEditor(context, design),
                                    icon: const Icon(Icons.edit_outlined, size: 17),
                                    label: const Text('Edit'),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                IconButton.outlined(
                                  tooltip: 'Export & Share design',
                                  onPressed: () => showDesignExportSheet(
                                    context: context,
                                    designName: design.name,
                                    pieceType: design.pieceType,
                                    craftStyle: design.craftStyle,
                                    metal: metal,
                                    gemstone: gem,
                                    bead: bead,
                                    pendant: design.pendant,
                                    pattern: design.pattern,
                                    decorations: design.decorations.toSet(),
                                    motif: design.motif,
                                  ),
                                  icon: const Icon(Icons.share_outlined, size: 18),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                IconButton.outlined(
                                  tooltip: 'Duplicate design',
                                  onPressed: () => _duplicate(context, provider, design),
                                  icon: const Icon(Icons.copy_outlined, size: 18),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                IconButton.outlined(
                                  tooltip: 'Delete design',
                                  onPressed: () => _confirmDelete(context, provider, design),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: AppColors.maroon,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context, null),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Design'),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: CircleAvatar(radius: 7, backgroundColor: color),
      label: Text(label),
    );
  }
}
