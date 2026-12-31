import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orniva/app.dart';
import 'package:orniva/constants/app_constants.dart';
import 'package:orniva/services/learning_service.dart';
import 'package:orniva/widgets/jewellery_photo.dart';

void main() {
  test('All 26 jewellery items use unique, existing local image files', () {
    const service = LearningService();
    final pieces = service.getFeaturedPieces();
    final paths = pieces.map((p) => p.imagePath).toList();

    expect(pieces.length, 26);
    expect(
      paths.toSet().length,
      pieces.length,
      reason: 'Each jewellery item should have its own distinct local photograph',
    );

    for (final piece in pieces) {
      final file = File(piece.imagePath);
      expect(
        file.existsSync(),
        isTrue,
        reason: 'Missing local asset file: ${piece.imagePath}',
      );
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(5000));
      final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8;
      final isPng = bytes[0] == 0x89 && bytes[1] == 0x50;
      expect(
        isJpeg || isPng,
        isTrue,
        reason: 'Invalid image header for ${piece.imagePath}',
      );
    }
  });

  testWidgets('Design Studio renders Heritage Design References with JewelleryPhoto', (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompletedKey: true,
    });

    await tester.pumpWidget(const OrnivaApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Design Studio'));
    await tester.pumpAndSettle();

    expect(find.text('Heritage Design References'), findsOneWidget);
    expect(find.byType(JewelleryPhoto), findsWidgets);
  });
}
