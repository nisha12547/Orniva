import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';
import '../constants/jewellery_options.dart';
import '../services/design_export_service.dart';
import 'design_preview_canvas.dart';

/// Opens a preview modal that exports the actual customised [DesignPreviewCanvas]
/// as a PNG image and shares it via native Android sharing options.
Future<void> showDesignExportSheet({
  required BuildContext context,
  required String designName,
  required String pieceType,
  required String craftStyle,
  required JewelleryOption metal,
  required JewelleryOption gemstone,
  required JewelleryOption bead,
  required String pendant,
  required String pattern,
  required Set<String> decorations,
  required String motif,
  DesignExportService service = const DesignExportService(),
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _DesignExportSheet(
      designName: designName,
      pieceType: pieceType,
      craftStyle: craftStyle,
      metal: metal,
      gemstone: gemstone,
      bead: bead,
      pendant: pendant,
      pattern: pattern,
      decorations: decorations,
      motif: motif,
      service: service,
    ),
  );
}

class _DesignExportSheet extends StatefulWidget {
  const _DesignExportSheet({
    required this.designName,
    required this.pieceType,
    required this.craftStyle,
    required this.metal,
    required this.gemstone,
    required this.bead,
    required this.pendant,
    required this.pattern,
    required this.decorations,
    required this.motif,
    required this.service,
  });

  final String designName;
  final String pieceType;
  final String craftStyle;
  final JewelleryOption metal;
  final JewelleryOption gemstone;
  final JewelleryOption bead;
  final String pendant;
  final String pattern;
  final Set<String> decorations;
  final String motif;
  final DesignExportService service;

  @override
  State<_DesignExportSheet> createState() => _DesignExportSheetState();
}

class _DesignExportSheetState extends State<_DesignExportSheet> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _isWorking = false;
  DesignExportResult? _exported;
  String? _errorMessage;

  String get _effectiveName =>
      widget.designName.trim().isEmpty ? '${widget.craftStyle} ${widget.pieceType}' : widget.designName.trim();

  Future<DesignExportResult?> _ensureExported() async {
    final existing = _exported;
    if (existing != null) return existing;

    final bytes = await widget.service.captureBoundaryPng(_boundaryKey);
    final result = await widget.service.savePng(_effectiveName, bytes);
    if (!mounted) return null;
    setState(() => _exported = result);
    return result;
  }

  Future<void> _handleExport() async {
    setState(() {
      _isWorking = true;
      _errorMessage = null;
    });
    try {
      final result = await _ensureExported();
      if (!mounted || result == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Exported ${result.fileName} (${result.readableSize})')),
        );
    } on DesignExportException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Export failed: $error');
    } finally {
      if (mounted) {
        setState(() => _isWorking = false);
      }
    }
  }

  Future<void> _handleShare() async {
    setState(() {
      _isWorking = true;
      _errorMessage = null;
    });
    try {
      final result = await _ensureExported();
      if (!mounted || result == null) return;
      await widget.service.shareExportedDesign(result, _effectiveName);
    } on DesignExportException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not share design: $error');
    } finally {
      if (mounted) {
        setState(() => _isWorking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Export & Share Design', style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'High-resolution PNG rendered directly from your customised preview.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Actual customised preview wrapped in RepaintBoundary for real PNG capture
            RepaintBoundary(
              key: _boundaryKey,
              child: DesignPreviewCanvas(
                designName: _effectiveName,
                pieceType: widget.pieceType,
                craftStyle: widget.craftStyle,
                metal: widget.metal,
                gemstone: widget.gemstone,
                bead: widget.bead,
                pendant: widget.pendant,
                pattern: widget.pattern,
                decorations: widget.decorations,
                motif: widget.motif,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            if (_exported != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded, color: colors.onSecondaryContainer),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Export confirmed',
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                          Text(
                            '${_exported!.fileName} (${_exported!.readableSize})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            if (_errorMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: colors.onErrorContainer),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: textTheme.bodySmall?.copyWith(color: colors.onErrorContainer),
                      ),
                    ),
                    TextButton(
                      onPressed: _isWorking ? null : _handleExport,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isWorking ? null : _handleExport,
                    icon: _isWorking
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.download_outlined, size: 18),
                    label: Text(_exported == null ? 'Export PNG' : 'Exported'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isWorking ? null : _handleShare,
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Share Design'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
