import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/jewellery_piece.dart';
import '../providers/orniva_provider.dart';
import '../widgets/jewellery_photo.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_page_container.dart';
import 'jewellery_detail_screen.dart';

/// Organised responsive side-by-side comparison screen for traditional jewellery.
class CompareScreen extends StatefulWidget {
  const CompareScreen({
    super.key,
    this.initialFirstPieceId,
    this.initialSecondPieceId,
    this.onOpenDesign,
  });

  final String? initialFirstPieceId;
  final String? initialSecondPieceId;
  final VoidCallback? onOpenDesign;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  String? _firstId;
  String? _secondId;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final pieces = OrnivaScope.of(context).featuredPieces;
    if (pieces.isEmpty) return;

    _firstId = widget.initialFirstPieceId ?? pieces.first.id;
    _secondId = widget.initialSecondPieceId ??
        pieces.firstWhere(
          (p) => p.id != _firstId,
          orElse: () => pieces.first,
        ).id;
  }

  void _swap() {
    setState(() {
      final temp = _firstId;
      _firstId = _secondId;
      _secondId = temp;
    });
  }

  Future<void> _pickPiece(bool isFirst, List<JewelleryPiece> pieces) async {
    final chosen = await showModalBottomSheet<JewelleryPiece>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PiecePickerSheet(pieces: pieces),
    );
    if (chosen == null) return;
    setState(() {
      if (isFirst) {
        _firstId = chosen.id;
      } else {
        _secondId = chosen.id;
      }
    });
  }

  void _openDetail(JewelleryPiece piece) {
    OrnivaScope.of(context).markPieceViewed(piece.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JewelleryDetailScreen(
          piece: piece,
          onDesignSimilar: widget.onOpenDesign ?? () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final pieces = provider.featuredPieces;
    if (pieces.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Compare Jewellery')),
        body: const Center(child: Text('No jewellery items available to compare.')),
      );
    }

    final first = provider.findPieceById(_firstId ?? '') ?? pieces.first;
    final second = provider.findPieceById(_secondId ?? '') ?? pieces.last;

    final rows = [
      (
        icon: Icons.place_outlined,
        label: 'Origin & Region',
        firstValue: '${first.origin}\n(${first.region})',
        secondValue: '${second.origin}\n(${second.region})',
      ),
      (
        icon: Icons.layers_outlined,
        label: 'Materials',
        firstValue: '${first.metalLabel} • ${first.gemstoneLabel}\n${first.material}',
        secondValue: '${second.metalLabel} • ${second.gemstoneLabel}\n${second.material}',
      ),
      (
        icon: Icons.design_services_outlined,
        label: 'Design',
        firstValue: '${first.category} • ${first.era}\n${first.description}',
        secondValue: '${second.category} • ${second.era}\n${second.description}',
      ),
      (
        icon: Icons.history_edu_outlined,
        label: 'History',
        firstValue: first.history,
        secondValue: second.history,
      ),
      (
        icon: Icons.auto_awesome_outlined,
        label: 'Cultural Significance',
        firstValue: first.culturalSignificance,
        secondValue: second.culturalSignificance,
      ),
      (
        icon: Icons.celebration_outlined,
        label: 'Traditional Uses',
        firstValue: first.traditionalUsage,
        secondValue: second.traditionalUsage,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Jewellery'),
        actions: [
          IconButton(
            tooltip: 'Swap items',
            onPressed: _swap,
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final sideBySide = constraints.maxWidth >= 520;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
            child: OrnivaPageContainer(
              maxWidth: 920,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selector photo header cards
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _CompareHeaderCard(
                          badge: 'ITEM A',
                          piece: first,
                          onChange: () => _pickPiece(true, pieces),
                          onOpen: () => _openDetail(first),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: sideBySide ? AppSpacing.sm : 4,
                          vertical: AppSpacing.xxxl,
                        ),
                        child: IconButton.filledTonal(
                          tooltip: 'Swap A and B',
                          constraints: const BoxConstraints.tightFor(
                            width: 36,
                            height: 36,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: _swap,
                          icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                        ),
                      ),
                      Expanded(
                        child: _CompareHeaderCard(
                          badge: 'ITEM B',
                          piece: second,
                          onChange: () => _pickPiece(false, pieces),
                          onOpen: () => _openDetail(second),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Comparison sections
                  for (final row in rows) ...[
                    _ComparisonSectionCard(
                      icon: row.icon,
                      title: row.label,
                      firstTitle: first.name,
                      firstValue: row.firstValue,
                      secondTitle: second.name,
                      secondValue: row.secondValue,
                      sideBySide: sideBySide,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CompareHeaderCard extends StatelessWidget {
  const _CompareHeaderCard({
    required this.badge,
    required this.piece,
    required this.onChange,
    required this.onOpen,
  });

  final String badge;
  final JewelleryPiece piece;
  final VoidCallback onChange;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onOpen,
            child: SizedBox(
              height: 120,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  JewelleryPhoto(piece: piece, fallbackIconSize: 28),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          color: AppColors.goldSoft,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  piece.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  piece.region,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(color: colors.secondary),
                ),
                const SizedBox(height: AppSpacing.xs),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onChange,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Change'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonSectionCard extends StatelessWidget {
  const _ComparisonSectionCard({
    required this.icon,
    required this.title,
    required this.firstTitle,
    required this.firstValue,
    required this.secondTitle,
    required this.secondValue,
    required this.sideBySide,
  });

  final IconData icon;
  final String title;
  final String firstTitle;
  final String firstValue;
  final String secondTitle;
  final String secondValue;
  final bool sideBySide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return OrnivaInfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: colors.secondary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg),
          if (sideBySide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ValueBlock(
                      badge: 'A • $firstTitle',
                      value: firstValue,
                    ),
                  ),
                  const VerticalDivider(width: AppSpacing.xl),
                  Expanded(
                    child: _ValueBlock(
                      badge: 'B • $secondTitle',
                      value: secondValue,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            _ValueBlock(badge: 'A • $firstTitle', value: firstValue),
            const Divider(height: AppSpacing.lg),
            _ValueBlock(badge: 'B • $secondTitle', value: secondValue),
          ],
        ],
      ),
    );
  }
}

class _ValueBlock extends StatelessWidget {
  const _ValueBlock({required this.badge, required this.value});

  final String badge;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          badge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall?.copyWith(
            color: colors.secondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(value, style: textTheme.bodyMedium),
      ],
    );
  }
}

class _PiecePickerSheet extends StatefulWidget {
  const _PiecePickerSheet({required this.pieces});

  final List<JewelleryPiece> pieces;

  @override
  State<_PiecePickerSheet> createState() => _PiecePickerSheetState();
}

class _PiecePickerSheetState extends State<_PiecePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final normalized = _query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? widget.pieces
        : widget.pieces.where((p) {
            return p.name.toLowerCase().contains(normalized) ||
                p.region.toLowerCase().contains(normalized) ||
                p.category.toLowerCase().contains(normalized);
          }).toList();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search jewellery to compare...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final piece = filtered[index];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: JewelleryPhoto(piece: piece, fallbackIconSize: 20),
                      ),
                    ),
                    title: Text(piece.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${piece.region} • ${piece.category}'),
                    onTap: () => Navigator.of(context).pop(piece),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
