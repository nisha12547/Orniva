import 'package:material_ui/material_ui.dart';

import '../database/local_database.dart';
import '../models/jewellery_category.dart';
import '../models/jewellery_craft.dart';
import '../models/jewellery_design.dart';
import '../models/jewellery_piece.dart';
import '../services/design_service.dart';
import '../services/learning_service.dart';

/// Pure Flutter state manager using ChangeNotifier (no external state package).
class OrnivaProvider extends ChangeNotifier {
  OrnivaProvider({
    DesignService? designService,
    LearningService? learningService,
  })  : _designService = designService ?? DesignService(LocalDatabase()),
        _learningService = learningService ?? const LearningService();

  final DesignService _designService;
  final LearningService _learningService;

  bool _isInitialized = false;
  bool _hasCompletedOnboarding = false;
  ThemeMode _themeMode = ThemeMode.system;
  List<JewelleryDesign> _designs = [];
  Set<String> _bookmarks = {};
  Set<String> _completedModules = {};
  Map<String, int> _quizScores = {};
  List<String> _recentlyViewedIds = [];

  bool get isInitialized => _isInitialized;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  ThemeMode get themeMode => _themeMode;
  List<JewelleryCraft> get crafts => _learningService.getAllCrafts();
  List<JewelleryCategory> get jewelleryCategories =>
      _learningService.getJewelleryCategories();
  List<JewelleryPiece> get featuredPieces => _learningService.getFeaturedPieces();
  List<RegionalCollection> get regionalCollections =>
      _learningService.getRegionalCollections();
  List<JewelleryDesign> get designs => List.unmodifiable(_designs);
  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);
  Set<String> get completedModules => Set.unmodifiable(_completedModules);
  Map<String, int> get quizScores => Map.unmodifiable(_quizScores);
  List<String> get recentlyViewedIds => List.unmodifiable(_recentlyViewedIds);

  List<JewelleryPiece> get recentlyViewedPieces => _recentlyViewedIds
      .map(_learningService.findPieceById)
      .whereType<JewelleryPiece>()
      .toList();

  List<JewelleryPiece> searchPieces(String query, {String? category}) =>
      _learningService.searchPieces(query, category: category);

  List<JewelleryPiece> piecesForRegion(String region) =>
      _learningService.getPiecesByRegion(region);

  List<JewelleryPiece> piecesForCategory(String categoryId) =>
      _learningService.getPiecesByCategoryId(categoryId);

  Future<void> initialize() async {
    if (_isInitialized) return;
    _designs = await _designService.loadDesigns();
    _bookmarks = await _designService.loadBookmarks();
    _completedModules = await _designService.loadCompletedModules();
    _quizScores = await _designService.loadQuizScores();
    _recentlyViewedIds = await _designService.loadRecentlyViewed();
    final savedTheme = await _designService.loadThemeModeName();
    _themeMode = _parseThemeMode(savedTheme);
    _hasCompletedOnboarding = await _designService.loadOnboardingCompleted();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    notifyListeners();
    await _designService.saveOnboardingCompleted(true);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _designService.saveThemeModeName(mode.name);
  }

  Future<void> toggleThemeMode() async {
    final next = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> addDesign(JewelleryDesign design) async {
    _designs = [design, ..._designs];
    notifyListeners();
    await _designService.saveDesigns(_designs);
  }

  Future<void> deleteDesign(String id) async {
    _designs = _designs.where((item) => item.id != id).toList();
    notifyListeners();
    await _designService.saveDesigns(_designs);
  }

  Future<void> toggleBookmark(String craftId) async {
    if (_bookmarks.contains(craftId)) {
      _bookmarks.remove(craftId);
    } else {
      _bookmarks.add(craftId);
    }
    notifyListeners();
    await _designService.saveBookmarks(_bookmarks);
  }

  Future<void> markModuleCompleted(String craftId) async {
    if (_completedModules.add(craftId)) {
      notifyListeners();
      await _designService.saveCompletedModules(_completedModules);
    }
  }

  Future<void> markPieceViewed(String pieceId) async {
    _recentlyViewedIds = [
      pieceId,
      ..._recentlyViewedIds.where((id) => id != pieceId),
    ].take(6).toList();
    notifyListeners();
    await _designService.saveRecentlyViewed(_recentlyViewedIds);
  }

  Future<void> clearRecentlyViewed() async {
    if (_recentlyViewedIds.isEmpty) return;
    _recentlyViewedIds = [];
    notifyListeners();
    await _designService.saveRecentlyViewed(_recentlyViewedIds);
  }

  Future<void> recordQuizScore(String quizId, int score) async {
    final previous = _quizScores[quizId] ?? 0;
    if (score >= previous) {
      _quizScores[quizId] = score;
      notifyListeners();
      await _designService.saveQuizScores(_quizScores);
    }
  }

  ThemeMode _parseThemeMode(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}

/// Built-in InheritedNotifier scope so widgets access [OrnivaProvider] cleanly.
class OrnivaScope extends InheritedNotifier<OrnivaProvider> {
  const OrnivaScope({
    super.key,
    required OrnivaProvider provider,
    required super.child,
  }) : super(notifier: provider);

  static OrnivaProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<OrnivaScope>();
    assert(scope != null, 'No OrnivaScope found in widget tree.');
    return scope!.notifier!;
  }
}
