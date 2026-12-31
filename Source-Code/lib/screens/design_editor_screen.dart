import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/design_component.dart';
import '../widgets/design_editor_canvas.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_section_header.dart';

/// Dedicated touch-interactive Jewellery Design Editor supporting add, remove,
/// resize, drag reposition, colour/shape customisation, undo, redo, and reset.
class DesignEditorScreen extends StatefulWidget {
  const DesignEditorScreen({
    super.key,
    this.initialMetalColor = AppColors.gold,
    this.initialGemColor = AppColors.maroon,
    this.initialBeadColor = const Color(0xFFF6EFE4),
  });

  final Color initialMetalColor;
  final Color initialGemColor;
  final Color initialBeadColor;

  @override
  State<DesignEditorScreen> createState() => _DesignEditorScreenState();
}

class _DesignEditorScreenState extends State<DesignEditorScreen> {
  static const List<Color> _paletteColors = [
    Color(0xFFC99A2E), // 22K Gold
    Color(0xFFC8CED4), // Silver
    Color(0xFFD89A8B), // Rose Gold
    Color(0xFF9B1B30), // Kemp Ruby
    Color(0xFF1E7B4F), // Emerald
    Color(0xFF214E8C), // Sapphire
    Color(0xFFF6EFE4), // Basra Pearl
    Color(0xFF28A3A8), // Firoza
    Color(0xFF7B4397), // Amethyst
  ];

  late List<DesignComponent> _components;
  final List<List<DesignComponent>> _undoStack = [];
  final List<List<DesignComponent>> _redoStack = [];
  String? _selectedId;
  int _nextId = 100;

  @override
  void initState() {
    super.initState();
    _components = _buildDefaultLayout();
    _selectedId = _components.first.id;
  }

  List<DesignComponent> _buildDefaultLayout() {
    return [
      DesignComponent(
        id: 'center_pendant',
        type: DesignComponentType.pendant,
        label: 'Center Pendant',
        x: 0.50,
        y: 0.56,
        scale: 1.35,
        color: widget.initialGemColor,
        secondaryColor: widget.initialMetalColor,
        shape: 'Lotus',
      ),
      DesignComponent(
        id: 'left_gem',
        type: DesignComponentType.gem,
        label: 'Left Gem',
        x: 0.30,
        y: 0.42,
        scale: 0.95,
        color: widget.initialGemColor,
        secondaryColor: widget.initialMetalColor,
        shape: 'Diamond',
      ),
      DesignComponent(
        id: 'right_gem',
        type: DesignComponentType.gem,
        label: 'Right Gem',
        x: 0.70,
        y: 0.42,
        scale: 0.95,
        color: widget.initialGemColor,
        secondaryColor: widget.initialMetalColor,
        shape: 'Diamond',
      ),
      DesignComponent(
        id: 'drop_pearl',
        type: DesignComponentType.pearl,
        label: 'Drop Pearl',
        x: 0.50,
        y: 0.78,
        scale: 0.70,
        color: widget.initialBeadColor,
        secondaryColor: widget.initialMetalColor,
        shape: 'Round',
      ),
    ];
  }

  DesignComponent? get _selectedComponent {
    if (_selectedId == null) return null;
    for (final c in _components) {
      if (c.id == _selectedId) return c;
    }
    return null;
  }

  void _pushUndoSnapshot() {
    _undoStack.add(List<DesignComponent>.from(_components));
    if (_undoStack.length > 30) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    setState(() {
      _redoStack.add(List<DesignComponent>.from(_components));
      _components = _undoStack.removeLast();
      if (_selectedId != null && !_components.any((c) => c.id == _selectedId)) {
        _selectedId = _components.isEmpty ? null : _components.first.id;
      }
    });
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    setState(() {
      _undoStack.add(List<DesignComponent>.from(_components));
      _components = _redoStack.removeLast();
      if (_selectedId != null && !_components.any((c) => c.id == _selectedId)) {
        _selectedId = _components.isEmpty ? null : _components.first.id;
      }
    });
  }

  void _reset() {
    _pushUndoSnapshot();
    setState(() {
      _components = _buildDefaultLayout();
      _selectedId = _components.first.id;
    });
  }

  void _addComponent(DesignComponentType type) {
    _pushUndoSnapshot();
    final id = 'comp_${_nextId++}';
    final offset = ((_components.length % 5) - 2) * 0.06;
    final defaultShape = switch (type) {
      DesignComponentType.gem => 'Diamond',
      DesignComponentType.pearl => 'Round',
      DesignComponentType.pendant => 'Teardrop',
      DesignComponentType.motif => 'Lotus',
      DesignComponentType.bead => 'Round',
      DesignComponentType.charm => 'Crescent',
    };
    final defaultColor =
        type == DesignComponentType.pearl ? widget.initialBeadColor : widget.initialGemColor;

    final created = DesignComponent(
      id: id,
      type: type,
      label: '${type.label} ${_components.length + 1}',
      x: 0.50 + offset,
      y: 0.34,
      scale: type == DesignComponentType.pearl ? 0.72 : 1.0,
      color: defaultColor,
      secondaryColor: widget.initialMetalColor,
      shape: defaultShape,
    );
    setState(() {
      _components = [..._components, created];
      _selectedId = id;
    });
  }

  void _removeSelected() {
    final target = _selectedId;
    if (target == null) return;
    _pushUndoSnapshot();
    setState(() {
      _components = _components.where((c) => c.id != target).toList();
      _selectedId = _components.isEmpty ? null : _components.last.id;
    });
  }

  void _updateSelected(DesignComponent Function(DesignComponent) updater, {bool snapshot = true}) {
    final target = _selectedId;
    if (target == null) return;
    if (snapshot) _pushUndoSnapshot();
    setState(() {
      _components = _components
          .map((c) => c.id == target ? updater(c) : c)
          .toList();
    });
  }

  void _duplicateSelected() {
    final selected = _selectedComponent;
    if (selected == null) return;
    _pushUndoSnapshot();
    final copy = selected.copyWith(
      id: 'comp_${_nextId++}',
      label: '${selected.label} Copy',
      x: selected.x + 0.08,
      y: selected.y + 0.06,
    );
    setState(() {
      _components = [..._components, copy];
      _selectedId = copy.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selected = _selectedComponent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Design Editor'),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: _undoStack.isEmpty ? null : _undo,
            icon: const Icon(Icons.undo_rounded),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: _redoStack.isEmpty ? null : _redo,
            icon: const Icon(Icons.redo_rounded),
          ),
          IconButton(
            tooltip: 'Reset canvas',
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          final canvasWidget = DesignEditorCanvas(
            components: _components,
            selectedId: _selectedId,
            onSelect: (id) => setState(() => _selectedId = id),
            onDragStart: (id) {
              setState(() => _selectedId = id);
              _pushUndoSnapshot();
            },
            onDragUpdate: (id, dx, dy) {
              setState(() {
                _components = _components
                    .map((c) => c.id == id ? c.copyWith(x: c.x + dx, y: c.y + dy) : c)
                    .toList();
              });
            },
          );

          final controls = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OrnivaSectionHeader(title: 'Add Jewellery Components'),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: DesignComponentType.values.map((type) {
                  return ActionChip(
                    avatar: Icon(type.icon, size: 16, color: colors.primary),
                    label: Text('Add ${type.label}'),
                    onPressed: () => _addComponent(type),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.xl),
              OrnivaSectionHeader(
                title: selected == null
                    ? 'Select a Component'
                    : 'Edit: ${selected.label}',
                actionLabel: selected == null ? null : 'Remove',
                onAction: selected == null ? null : _removeSelected,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (selected == null)
                OrnivaInfoCard(
                  child: Text(
                    'Tap any gem, pearl, or pendant on the canvas to resize, reposition, or customise it.',
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                )
              else
                OrnivaInfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Resize control
                      Row(
                        children: [
                          Text('Size', style: textTheme.titleSmall),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Decrease size',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _updateSelected(
                              (c) => c.copyWith(scale: c.scale - 0.15),
                            ),
                            icon: const Icon(Icons.remove_circle_outline_rounded),
                          ),
                          Text('${(selected.scale * 100).round()}%', style: textTheme.labelLarge),
                          IconButton(
                            tooltip: 'Increase size',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _updateSelected(
                              (c) => c.copyWith(scale: c.scale + 0.15),
                            ),
                            icon: const Icon(Icons.add_circle_outline_rounded),
                          ),
                        ],
                      ),
                      Slider(
                        value: selected.scale,
                        min: 0.5,
                        max: 2.2,
                        onChangeStart: (_) => _pushUndoSnapshot(),
                        onChanged: (value) => _updateSelected(
                          (c) => c.copyWith(scale: value),
                          snapshot: false,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Precision reposition buttons
                      Text('Reposition (or drag on canvas)', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            tooltip: 'Move left',
                            onPressed: () => _updateSelected(
                              (c) => c.copyWith(x: c.x - 0.05),
                            ),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          IconButton(
                            tooltip: 'Move up',
                            onPressed: () => _updateSelected(
                              (c) => c.copyWith(y: c.y - 0.05),
                            ),
                            icon: const Icon(Icons.arrow_upward_rounded),
                          ),
                          IconButton(
                            tooltip: 'Move down',
                            onPressed: () => _updateSelected(
                              (c) => c.copyWith(y: c.y + 0.05),
                            ),
                            icon: const Icon(Icons.arrow_downward_rounded),
                          ),
                          IconButton(
                            tooltip: 'Move right',
                            onPressed: () => _updateSelected(
                              (c) => c.copyWith(x: c.x + 0.05),
                            ),
                            icon: const Icon(Icons.arrow_forward_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Shape selector
                      Text('Shape', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: DesignComponent.shapes.map((shape) {
                          return ChoiceChip(
                            label: Text(shape),
                            selected: selected.shape == shape,
                            onSelected: (_) => _updateSelected(
                              (c) => c.copyWith(shape: shape),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Colour swatch selector
                      Text('Primary Colour', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: _paletteColors.map((swatch) {
                          final active = selected.color.toARGB32() == swatch.toARGB32();
                          return GestureDetector(
                            onTap: () => _updateSelected(
                              (c) => c.copyWith(color: swatch),
                            ),
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: swatch,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: active ? colors.primary : colors.outline,
                                  width: active ? 2.6 : 1.2,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _duplicateSelected,
                              icon: const Icon(Icons.copy_outlined, size: 18),
                              label: const Text('Duplicate'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: _removeSelected,
                              icon: Icon(Icons.delete_outline_rounded, size: 18, color: colors.error),
                              label: Text('Remove', style: TextStyle(color: colors.error)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          );

          if (wide) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 3, child: canvasWidget),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(child: controls),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                SizedBox(height: 300, child: canvasWidget),
                const SizedBox(height: AppSpacing.xl),
                controls,
              ],
            ),
          );
        },
      ),
    );
  }
}
