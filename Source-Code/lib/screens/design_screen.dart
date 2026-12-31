import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/design_templates.dart';
import '../constants/jewellery_options.dart';
import '../models/jewellery_design.dart';
import '../providers/orniva_provider.dart';
import '../utils/validators.dart';
import '../widgets/design_export_sheet.dart';
import '../widgets/design_preview_canvas.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';
import 'design_editor_screen.dart';
import 'my_designs_screen.dart';

/// Interactive Jewellery Design Studio with live preview reflecting every
/// metal, stone, bead, pendant, pattern, and decorative element selection.
class DesignScreen extends StatefulWidget {
  const DesignScreen({
    super.key,
    this.editingDesign,
  });

  final JewelleryDesign? editingDesign;

  @override
  State<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends State<DesignScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();

  String _pieceType = JewelleryOptions.pieceTypes.first;
  String _craftStyle = JewelleryOptions.craftStyles.first;
  String _metalId = JewelleryOptions.metals.first.id;
  String _gemstoneId = JewelleryOptions.gemstones.first.id;
  String _beadId = JewelleryOptions.beads.first.id;
  String _pendant = JewelleryOptions.pendants.first;
  String _pattern = JewelleryOptions.patterns.first;
  Set<String> _decorations = {'Sparkles'};
  String _motif = JewelleryOptions.motifs.first;
  String? _selectedTemplateId;

  bool get _isEditing => widget.editingDesign != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.editingDesign;
    if (existing != null) {
      _nameController.text = existing.name;
      _notesController.text = existing.notes;
      _pieceType = existing.pieceType;
      _craftStyle = existing.craftStyle;
      _metalId = existing.metalId;
      _gemstoneId = existing.gemstoneId;
      _beadId = existing.beadId;
      _pendant = existing.pendant;
      _pattern = existing.pattern;
      _decorations = Set<String>.from(existing.decorations);
      _motif = existing.motif;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  JewelleryOption get _currentMetal => JewelleryOptions.metals.firstWhere(
        (m) => m.id == _metalId,
        orElse: () => JewelleryOptions.metals.first,
      );

  JewelleryOption get _currentGemstone => JewelleryOptions.gemstones.firstWhere(
        (g) => g.id == _gemstoneId,
        orElse: () => JewelleryOptions.gemstones.first,
      );

  JewelleryOption get _currentBead => JewelleryOptions.beads.firstWhere(
        (b) => b.id == _beadId,
        orElse: () => JewelleryOptions.beads.first,
      );

  void _applyTemplate(DesignBaseTemplate template) {
    setState(() {
      _selectedTemplateId = template.id;
      _pieceType = template.pieceType;
      _craftStyle = template.craftStyle;
      _metalId = template.metalId;
      _gemstoneId = template.gemstoneId;
      _beadId = template.beadId;
      _pendant = template.pendant;
      _pattern = template.pattern;
      _decorations = Set<String>.from(template.decorations);
      _motif = template.motif;
      _nameController.text = template.title;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Loaded "${template.title}" into Live Preview')),
      );
  }

  void _resetStudio() {
    _nameController.clear();
    _notesController.clear();
    setState(() {
      _selectedTemplateId = null;
      _pieceType = JewelleryOptions.pieceTypes.first;
      _craftStyle = JewelleryOptions.craftStyles.first;
      _metalId = JewelleryOptions.metals.first.id;
      _gemstoneId = JewelleryOptions.gemstones.first.id;
      _beadId = JewelleryOptions.beads.first.id;
      _pendant = JewelleryOptions.pendants.first;
      _pattern = JewelleryOptions.patterns.first;
      _decorations = {'Sparkles'};
      _motif = JewelleryOptions.motifs.first;
    });
  }

  void _toggleDecoration(String element) {
    setState(() {
      final updated = Set<String>.from(_decorations);
      if (!updated.add(element)) {
        updated.remove(element);
      }
      _decorations = updated;
    });
  }

  void _openExportSheet() {
    showDesignExportSheet(
      context: context,
      designName: _nameController.text,
      pieceType: _pieceType,
      craftStyle: _craftStyle,
      metal: _currentMetal,
      gemstone: _currentGemstone,
      bead: _currentBead,
      pendant: _pendant,
      pattern: _pattern,
      decorations: _decorations,
      motif: _motif,
    );
  }

  Future<void> _saveDesign(OrnivaProvider provider) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final now = DateTime.now();
    final existing = widget.editingDesign;
    final design = JewelleryDesign(
      id: existing?.id ?? 'design_${now.microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      pieceType: _pieceType,
      craftStyle: _craftStyle,
      metalId: _metalId,
      gemstoneId: _gemstoneId,
      beadId: _beadId,
      pendant: _pendant,
      pattern: _pattern,
      decorations: _decorations.toList()..sort(),
      motif: _motif,
      notes: _notesController.text.trim(),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    if (existing != null) {
      await provider.updateDesign(design);
    } else {
      await provider.addDesign(design);
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            existing != null
                ? 'Updated "${design.name}" in My Designs'
                : '"${design.name}" saved to Saved Collection → Designs',
          ),
        ),
      );
    if (existing != null) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final inspirationPieces = provider.featuredPieces.take(6).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Design' : 'Design Studio'),
        actions: [
          if (!_isEditing)
            IconButton(
              tooltip: 'My Designs',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MyDesignsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.folder_special_outlined),
            ),
          IconButton(
            tooltip: 'Export & Share',
            onPressed: _openExportSheet,
            icon: const Icon(Icons.share_outlined),
          ),
          TextButton.icon(
            onPressed: _resetStudio,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reset'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Live Preview Area
                DesignPreviewCanvas(
                  designName: _nameController.text,
                  pieceType: _pieceType,
                  craftStyle: _craftStyle,
                  metal: _currentMetal,
                  gemstone: _currentGemstone,
                  bead: _currentBead,
                  pendant: _pendant,
                  pattern: _pattern,
                  decorations: _decorations,
                  motif: _motif,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DesignEditorScreen(
                            initialMetalColor: _currentMetal.swatch,
                            initialGemColor: _currentGemstone.swatch,
                            initialBeadColor: _currentBead.id == 'none'
                                ? const Color(0xFFF6EFE4)
                                : _currentBead.swatch,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.touch_app_outlined, size: 18),
                    label: const Text('Open Interactive Editor'),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 2. Jewellery Type Selector
                const OrnivaSectionHeader(title: 'Select Jewellery Type'),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: JewelleryOptions.pieceTypes.map((type) {
                      final selected = _pieceType == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          selected: selected,
                          avatar: Icon(
                            _iconForPieceType(type),
                            size: 16,
                            color: selected
                                ? colors.onSecondaryContainer
                                : colors.onSurfaceVariant,
                          ),
                          label: Text(type),
                          onSelected: (_) => setState(() => _pieceType = type),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 3. Ready-Made Base Designs
                const OrnivaSectionHeader(title: 'Ready-Made Base Designs'),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 176,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DesignTemplates.presets.length,
                    separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final template = DesignTemplates.presets[index];
                      final isSelected = _selectedTemplateId == template.id;
                      return SizedBox(
                        width: 152,
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                            side: BorderSide(
                              color: isSelected ? colors.secondary : colors.outline,
                              width: isSelected ? 2.2 : 1,
                            ),
                          ),
                          child: InkWell(
                            onTap: () => _applyTemplate(template),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 108,
                                  width: double.infinity,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        template.imagePath,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          color: colors.primaryContainer,
                                          child: Icon(
                                            _iconForPieceType(template.pieceType),
                                            color: colors.primary,
                                          ),
                                        ),
                                      ),
                                      if (isSelected)
                                        Positioned(
                                          top: 6,
                                          right: 6,
                                          child: CircleAvatar(
                                            radius: 12,
                                            backgroundColor: colors.secondary,
                                            child: const Icon(
                                              Icons.check_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(AppSpacing.sm),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          template.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelLarge?.copyWith(fontSize: 12.5),
                                        ),
                                        Text(
                                          template.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 4. Interactive Customisation Options
                const OrnivaSectionHeader(title: 'Customise Your Jewellery'),
                const SizedBox(height: AppSpacing.sm),
                OrnivaInfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Metal & Colour', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: JewelleryOptions.metals.map((metal) {
                          return ChoiceChip(
                            selected: _metalId == metal.id,
                            avatar: CircleAvatar(radius: 8, backgroundColor: metal.swatch),
                            label: Text(metal.label),
                            onSelected: (_) => setState(() => _metalId = metal.id),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Stones', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: JewelleryOptions.gemstones.map((gem) {
                          return ChoiceChip(
                            selected: _gemstoneId == gem.id,
                            avatar: CircleAvatar(radius: 8, backgroundColor: gem.swatch),
                            label: Text(gem.label),
                            onSelected: (_) => setState(() => _gemstoneId = gem.id),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Beads', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: JewelleryOptions.beads.map((bead) {
                          return ChoiceChip(
                            selected: _beadId == bead.id,
                            avatar: CircleAvatar(radius: 8, backgroundColor: bead.swatch),
                            label: Text(bead.label),
                            onSelected: (_) => setState(() => _beadId = bead.id),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Pendants', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: JewelleryOptions.pendants.map((pendant) {
                          return ChoiceChip(
                            selected: _pendant == pendant,
                            label: Text(pendant),
                            onSelected: (_) => setState(() => _pendant = pendant),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Patterns', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: JewelleryOptions.patterns.map((pattern) {
                          return ChoiceChip(
                            selected: _pattern == pattern,
                            label: Text(pattern),
                            onSelected: (_) => setState(() => _pattern = pattern),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Decorative Elements', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: JewelleryOptions.decorativeElements.map((element) {
                          return FilterChip(
                            selected: _decorations.contains(element),
                            label: Text(element),
                            onSelected: (_) => _toggleDecoration(element),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Craft Style', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: JewelleryOptions.craftStyles.map((style) {
                          return ChoiceChip(
                            selected: _craftStyle == style,
                            label: Text(style),
                            onSelected: (_) => setState(() => _craftStyle = style),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Traditional Motif', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: JewelleryOptions.motifs.map((motif) {
                          return ChoiceChip(
                            selected: _motif == motif,
                            label: Text(motif),
                            onSelected: (_) => setState(() => _motif = motif),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 5. Name & Save Concept
                const OrnivaSectionHeader(title: 'Save Your Concept'),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _nameController,
                  validator: AppValidators.designName,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Design name',
                    hintText: 'e.g., Royal Lotus Kundan Choker',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _notesController,
                  validator: AppValidators.notes,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Artisan notes (optional)',
                    hintText: 'Add inspiration, finish, or occasion notes...',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _saveDesign(provider),
                        icon: Icon(
                          _isEditing ? Icons.save_outlined : Icons.bookmark_add_outlined,
                          size: 18,
                        ),
                        label: Text(_isEditing ? 'Save changes' : 'Save design offline'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: _openExportSheet,
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text('Export'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 6. Heritage Design References (genuine offline photos)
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
      ),
    );
  }

  IconData _iconForPieceType(String type) {
    return switch (type) {
      'Necklace' || 'Choker' => Icons.diamond_outlined,
      'Jhumka Earrings' => Icons.flare_outlined,
      'Bangle' => Icons.radio_button_unchecked_rounded,
      'Ring' => Icons.adjust_rounded,
      'Anklet' => Icons.grain_outlined,
      'Waist Belt' => Icons.horizontal_rule_rounded,
      'Maang Tikka' => Icons.auto_awesome_outlined,
      _ => Icons.diamond_outlined,
    };
  }
}
