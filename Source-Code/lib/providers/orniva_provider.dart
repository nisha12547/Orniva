import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../database/local_database.dart';
import '../database/orniva_sqlite_database.dart';
import '../models/jewellery_category.dart';
import '../models/jewellery_craft.dart';
import '../models/jewellery_design.dart';
import '../models/jewellery_filter.dart';
import '../models/jewellery_piece.dart';
import '../models/learning_stats.dart';
import '../models/quiz_question.dart';
import '../models/user_preferences.dart';
import '../services/design_service.dart';
import '../services/learning_service.dart';

/// Pure Flutter state manager using ChangeNotifier backed by local SQLite + prefs.
class OrnivaProvider extends ChangeNotifier {
  OrnivaProvider({
    DesignService? designService,
    LearningService? learningService,
    this._sqliteDatabase,
  })  : _designService = designService ?? DesignService(LocalDatabase()),
        _learningService = learningService ?? const LearningService();

  final DesignService _designService;
  final LearningService _learningService;
  OrnivaSqliteDatabase? _sqliteDatabase;

  bool _isInitialized = false;
  Future<void>? _initFuture;
  bool _sqliteActive = false;
  ThemeMode _themeMode = ThemeMode.system;
  UserPreferences _userPreferences = const UserPreferences();
  List<JewelleryPiece> _catalogPieces = LearningService.featuredPieces;
  List<QuizQuestion> _quizQuestions = LearningService.quizQuestions;
  List<QuizResultRecord> _quizResults = [];
  List<JewelleryDesign> _designs = [];
  Set<String> _bookmarks = {};
  Set<String> _completedModules = {};
  Map<String, int> _quizScores = {};
  List<String> _recentlyViewedIds = [];

  bool get isInitialized => _isInitialized;
  bool get sqliteActive => _sqliteActive;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool _hasCompletedOnboarding = false;
  ThemeMode get themeMode => _themeMode;
  UserPreferences get userPreferences => _userPreferences;
  List<JewelleryCraft> get crafts => _learningService.getAllCrafts();
  List<JewelleryCategory> get jewelleryCategories =>
      _learningService.getJewelleryCategories();
  List<JewelleryPiece> get featuredPieces => List.unmodifiable(_catalogPieces);
  List<RegionalCollection> get regionalCollections =>
      _learningService.getRegionalCollections();
  List<JewelleryDesign> get designs => List.unmodifiable(_designs);
  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);
  Set<String> get completedModules => Set.unmodifiable(_completedModules);
  Map<String, int> get quizScores => Map.unmodifiable(_quizScores);
  List<QuizResultRecord> get quizResults => List.unmodifiable(_quizResults);
  List<String> get recentlyViewedIds => List.unmodifiable(_recentlyViewedIds);

  List<QuizQuestion> questionsForMode(QuizMode mode) =>
      _quizQuestions.where((q) => q.mode == mode.id).toList();

  LearningStats get learningStats {
    final totalCrafts = crafts.length;
    final completedCrafts = _completedModules.length;
    final totalQuizModes = QuizMode.values.length;
    final completedQuizModes =
        QuizMode.values.where((m) => _quizScores.containsKey(m.id)).length;

    var totalBest = 0;
    var totalPossibleBest = 0;
    for (final mode in QuizMode.values) {
      if (_quizScores.containsKey(mode.id)) {
        totalBest += _quizScores[mode.id] ?? 0;
        totalPossibleBest += questionsForMode(mode).length;
      }
    }

    var attemptScoreSum = 0;
    var attemptTotalSum = 0;
    for (final record in _quizResults) {
      attemptScoreSum += record.score;
      attemptTotalSum += record.total;
    }

    final accuracyPercent = attemptTotalSum > 0
        ? ((attemptScoreSum / attemptTotalSum) * 100).round()
        : (totalPossibleBest > 0
            ? ((totalBest / totalPossibleBest) * 100).round()
            : 0);

    final savedJewelleryCount = _bookmarks
        .where((id) => findPieceById(id) != null)
        .length;

    return LearningStats(
      totalCrafts: totalCrafts,
      completedCrafts: completedCrafts,
      totalQuizModes: totalQuizModes,
      completedQuizModes: completedQuizModes,
      totalQuizAttempts: _quizResults.length,
      totalBestScore: totalBest,
      totalPossibleBestScore: totalPossibleBest,
      totalAccuracyPercent: accuracyPercent,
      savedJewelleryCount: savedJewelleryCount,
      savedDesignsCount: _designs.length,
      recentlyViewedCount: recentlyViewedPieces.length,
    );
  }

  JewelleryPiece? findPieceById(String id) {
    for (final piece in _catalogPieces) {
      if (piece.id == id) return piece;
    }
    return null;
  }

  List<JewelleryPiece> get recentlyViewedPieces => _recentlyViewedIds
      .map(findPieceById)
      .whereType<JewelleryPiece>()
      .toList();

  List<JewelleryPiece> queryPieces(JewelleryFilter filter) =>
      filter.apply(_catalogPieces);

  List<JewelleryPiece> searchPieces(String query, {String? category}) =>
      JewelleryFilter(
        query: query,
        craftCategory: category ?? 'All',
      ).apply(_catalogPieces);

  List<JewelleryPiece> piecesForRegion(String region) {
    final target = region.toLowerCase();
    return _catalogPieces
        .where((piece) => piece.region.toLowerCase() == target)
        .toList();
  }

  List<JewelleryPiece> piecesForCategory(String categoryId) {
    return _catalogPieces
        .where((piece) => piece.categoryId == categoryId)
        .toList();
  }

  Future<void> initialize() {
    if (_isInitialized) return Future.value();
    return _initFuture ??= _performInitialize();
  }

  Future<void> _performInitialize() async {

    // Load structured jewellery catalog from local SQLite when available (non-web).
    if (!kIsWeb) {
      try {
        _sqliteDatabase ??= OrnivaSqliteDatabase();
        await _sqliteDatabase!.seedIfEmpty();
        final dbItems = await _sqliteDatabase!.getAllJewellery();
        if (dbItems.isNotEmpty) {
          _catalogPieces = dbItems;
          _sqliteActive = true;
        }
        final dbQuestions = await _sqliteDatabase!.getQuizQuestions();
        if (dbQuestions.isNotEmpty) {
          _quizQuestions = dbQuestions;
        }
        _quizResults = await _sqliteDatabase!.getQuizResults();
      } catch (_) {
        // Gracefully fall back to bundled seed list in environments without SQLite bindings.
        _catalogPieces = LearningService.featuredPieces;
        _sqliteActive = false;
      }
    }

    _designs = await _designService.loadDesigns();
    if (_sqliteActive && _sqliteDatabase != null) {
      final sqlDesigns = await _sqliteDatabase!.getAllDesigns();
      if (sqlDesigns.isNotEmpty) {
        _designs = sqlDesigns;
      } else if (_designs.isNotEmpty) {
        for (final legacy in _designs) {
          await _sqliteDatabase!.upsertDesign(legacy);
        }
      }
    }
    _bookmarks = await _designService.loadBookmarks();
    if (_sqliteActive && _sqliteDatabase != null) {
      final sqlFavourites = await _sqliteDatabase!.getFavouriteIds();
      if (sqlFavourites.isNotEmpty) {
        _bookmarks = sqlFavourites.toSet();
      } else if (_bookmarks.isNotEmpty) {
        for (final id in _bookmarks) {
          await _sqliteDatabase!.addFavourite(id);
        }
      }
    }
    _completedModules = await _designService.loadCompletedModules();
    _quizScores = await _designService.loadQuizScores();
    _recentlyViewedIds = await _designService.loadRecentlyViewed();
    _userPreferences = await _designService.loadUserPreferences();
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
    if (_sqliteActive && _sqliteDatabase != null) {
      await _sqliteDatabase!.upsertDesign(design);
    }
  }

  Future<void> updateDesign(JewelleryDesign design) async {
    final stamped = design.copyWith(updatedAt: DateTime.now());
    _designs = [
      stamped,
      ..._designs.where((item) => item.id != stamped.id),
    ];
    notifyListeners();
    await _designService.saveDesigns(_designs);
    if (_sqliteActive && _sqliteDatabase != null) {
      await _sqliteDatabase!.upsertDesign(stamped);
    }
  }

  Future<JewelleryDesign> duplicateDesign(JewelleryDesign source) async {
    final now = DateTime.now();
    final copy = source.copyWith(
      id: 'design_${now.microsecondsSinceEpoch}',
      name: '${source.name} (Copy)',
      createdAt: now,
      updatedAt: now,
    );
    await addDesign(copy);
    return copy;
  }

  Future<void> deleteDesign(String id) async {
    _designs = _designs.where((item) => item.id != id).toList();
    notifyListeners();
    await _designService.saveDesigns(_designs);
    if (_sqliteActive && _sqliteDatabase != null) {
      await _sqliteDatabase!.deleteDesign(id);
    }
  }

  Future<void> toggleBookmark(String craftId) async {
    final removing = _bookmarks.contains(craftId);
    if (removing) {
      _bookmarks.remove(craftId);
    } else {
      _bookmarks.add(craftId);
    }
    notifyListeners();
    await _designService.saveBookmarks(_bookmarks);
    if (_sqliteActive && _sqliteDatabase != null) {
      if (removing) {
        await _sqliteDatabase!.removeFavourite(craftId);
      } else {
        await _sqliteDatabase!.addFavourite(craftId);
      }
    }
  }

  Future<void> clearBookmarks() async {
    if (_bookmarks.isEmpty) return;
    _bookmarks.clear();
    notifyListeners();
    await _designService.saveBookmarks(_bookmarks);
    if (_sqliteActive && _sqliteDatabase != null) {
      await _sqliteDatabase!.clearFavourites();
    }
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

  Future<void> updateUserPreferences(UserPreferences preferences) async {
    _userPreferences = preferences;
    notifyListeners();
    await _designService.saveUserPreferences(preferences);
  }

  Future<void> resetUserPreferences() async {
    _userPreferences = const UserPreferences();
    _themeMode = ThemeMode.system;
    notifyListeners();
    await _designService.saveUserPreferences(_userPreferences);
    await _designService.saveThemeModeName(ThemeMode.system.name);
  }

  Future<void> resetAllProgressAndData() async {
    _designs = [];
    _bookmarks.clear();
    _completedModules.clear();
    _quizScores = {};
    _quizResults = [];
    _recentlyViewedIds = [];
    _userPreferences = const UserPreferences();
    _themeMode = ThemeMode.system;
    notifyListeners();

    await _designService.saveDesigns(const []);
    await _designService.saveBookmarks(const {});
    await _designService.saveCompletedModules(const {});
    await _designService.saveQuizScores(const {});
    await _designService.saveRecentlyViewed(const []);
    await _designService.saveUserPreferences(_userPreferences);
    await _designService.saveThemeModeName(ThemeMode.system.name);

    if (_sqliteActive && _sqliteDatabase != null) {
      await _sqliteDatabase!.clearFavourites();
      await _sqliteDatabase!.clearDesignsAndQuizResults();
    }
  }

  Future<void> recordQuizScore(String quizId, int score, {int total = 1}) async {
    final record = QuizResultRecord(
      id: 'qr_${DateTime.now().microsecondsSinceEpoch}',
      mode: quizId,
      score: score,
      total: total,
      completedAt: DateTime.now(),
    );
    _quizResults = [record, ..._quizResults];
    final previous = _quizScores[quizId] ?? 0;
    if (score >= previous) {
      _quizScores[quizId] = score;
    }
    notifyListeners();
    await _designService.saveQuizScores(_quizScores);
    if (_sqliteActive && _sqliteDatabase != null) {
      await _sqliteDatabase!.saveQuizResult(record);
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
