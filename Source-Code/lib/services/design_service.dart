import 'dart:convert';

import '../constants/app_constants.dart';
import '../database/local_database.dart';
import '../models/jewellery_design.dart';
import '../models/user_preferences.dart';

class DesignService {
  DesignService(this._database);

  final LocalDatabase _database;

  Future<List<JewelleryDesign>> loadDesigns() async {
    final rows = await _database.readJsonList(AppConstants.savedDesignsKey);
    return rows.map(JewelleryDesign.fromJson).toList();
  }

  Future<void> saveDesigns(List<JewelleryDesign> designs) async {
    await _database.writeJsonList(
      AppConstants.savedDesignsKey,
      designs.map((design) => design.toJson()).toList(),
    );
  }

  Future<Set<String>> loadBookmarks() async {
    final ids = await _database.readStringList(AppConstants.bookmarksKey);
    return ids.toSet();
  }

  Future<void> saveBookmarks(Set<String> bookmarkIds) async {
    await _database.writeStringList(
      AppConstants.bookmarksKey,
      bookmarkIds.toList(),
    );
  }

  Future<Set<String>> loadCompletedModules() async {
    final ids = await _database.readStringList(AppConstants.completedModulesKey);
    return ids.toSet();
  }

  Future<void> saveCompletedModules(Set<String> moduleIds) async {
    await _database.writeStringList(
      AppConstants.completedModulesKey,
      moduleIds.toList(),
    );
  }

  Future<Map<String, int>> loadQuizScores() async {
    return _database.readIntMap(AppConstants.quizScoresKey);
  }

  Future<void> saveQuizScores(Map<String, int> scores) async {
    await _database.writeIntMap(AppConstants.quizScoresKey, scores);
  }

  Future<String?> loadThemeModeName() async {
    return _database.readString(AppConstants.themeModeKey);
  }

  Future<void> saveThemeModeName(String modeName) async {
    await _database.writeString(AppConstants.themeModeKey, modeName);
  }

  Future<bool> loadOnboardingCompleted() async {
    return _database.readBool(AppConstants.onboardingCompletedKey);
  }

  Future<void> saveOnboardingCompleted(bool completed) async {
    await _database.writeBool(AppConstants.onboardingCompletedKey, completed);
  }

  Future<List<String>> loadRecentlyViewed() async {
    return _database.readStringList(AppConstants.recentlyViewedKey);
  }

  Future<void> saveRecentlyViewed(List<String> pieceIds) async {
    await _database.writeStringList(AppConstants.recentlyViewedKey, pieceIds);
  }

  Future<UserPreferences> loadUserPreferences() async {
    final raw = await _database.readString(AppConstants.userPreferencesKey);
    if (raw == null || raw.isEmpty) return const UserPreferences();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserPreferences.fromJson(decoded);
      }
      if (decoded is Map) {
        return UserPreferences.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return const UserPreferences();
    }
    return const UserPreferences();
  }

  Future<void> saveUserPreferences(UserPreferences preferences) async {
    await _database.writeString(
      AppConstants.userPreferencesKey,
      jsonEncode(preferences.toJson()),
    );
  }
}
