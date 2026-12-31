import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/database/local_database.dart';
import 'package:orniva/models/jewellery_design.dart';
import 'package:orniva/providers/orniva_provider.dart';
import 'package:orniva/services/design_service.dart';
import 'package:orniva/services/learning_service.dart';
import 'package:orniva/utils/formatters.dart';
import 'package:orniva/utils/validators.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('JewelleryDesign serializes and deserializes cleanly', () {
    final original = JewelleryDesign(
      id: 'd1',
      name: 'Royal Lotus Choker',
      pieceType: 'Choker',
      craftStyle: 'Kundan',
      metalId: 'gold_24k',
      gemstoneId: 'ruby',
      motif: 'Lotus',
      notes: 'Bridal heirloom concept',
      createdAt: DateTime(2026, 12, 31),
    );

    final restored = JewelleryDesign.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.name, original.name);
    expect(restored.pieceType, original.pieceType);
    expect(restored.craftStyle, original.craftStyle);
    expect(restored.createdAt, original.createdAt);
  });

  test('Validators and formatters work correctly', () {
    expect(AppValidators.designName(''), isNotNull);
    expect(AppValidators.designName('ab'), isNotNull);
    expect(AppValidators.designName('Temple Jhumka'), isNull);
    expect(AppFormatters.shortDate(DateTime(2026, 12, 31)), '31 Dec 2026');
    expect(AppFormatters.pluralize(1, 'Craft'), '1 Craft');
    expect(AppFormatters.pluralize(4, 'Craft'), '4 Crafts');
  });

  test('LearningService provides offline crafts and quiz questions', () {
    const service = LearningService();
    expect(service.getAllCrafts().length, greaterThanOrEqualTo(4));
    expect(service.findCraftById('kundan')?.name, 'Kundan Jewellery');
    expect(service.getQuizQuestions().isNotEmpty, isTrue);
  });

  test('OrnivaProvider persists designs and bookmarks locally', () async {
    final prefs = await SharedPreferences.getInstance();
    final db = LocalDatabase(prefs: prefs);
    final provider = OrnivaProvider(designService: DesignService(db));
    await provider.initialize();

    final design = JewelleryDesign(
      id: 'd2',
      name: 'Peacock Vanki',
      pieceType: 'Bangle',
      craftStyle: 'Temple',
      metalId: 'gold_22k',
      gemstoneId: 'emerald',
      motif: 'Peacock',
      notes: 'Matte finish',
      createdAt: DateTime(2026, 12, 31),
    );

    await provider.addDesign(design);
    await provider.toggleBookmark('kundan');
    await provider.markModuleCompleted('temple');
    await provider.recordQuizScore('q1', 1);

    final reloaded = OrnivaProvider(designService: DesignService(db));
    await reloaded.initialize();
    expect(reloaded.designs.length, 1);
    expect(reloaded.designs.first.name, 'Peacock Vanki');
    expect(reloaded.bookmarks.contains('kundan'), isTrue);
    expect(reloaded.completedModules.contains('temple'), isTrue);
    expect(reloaded.quizScores['q1'], 1);
  });
}
