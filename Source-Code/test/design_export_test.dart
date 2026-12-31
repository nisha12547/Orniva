import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:orniva/constants/jewellery_options.dart';
import 'package:orniva/services/design_export_service.dart';
import 'package:orniva/theme/app_theme.dart';
import 'package:orniva/widgets/design_export_sheet.dart';
import 'package:orniva/widgets/design_preview_canvas.dart';

void main() {
  test('buildFileName sanitizes design name into safe PNG filename', () {
    final name = DesignExportService.buildFileName(
      'Royal Lotus Kundan Choker!!',
      now: DateTime.fromMillisecondsSinceEpoch(1700000000000),
    );
    expect(name, 'royal_lotus_kundan_choker_1700000000000.png');
  });

  testWidgets('RepaintBoundary rasterizes actual customised DesignPreviewCanvas to real PNG', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: RepaintBoundary(
                key: key,
                child: DesignPreviewCanvas(
                  designName: 'Rose Gold Choker',
                  pieceType: 'Choker',
                  craftStyle: 'Polki',
                  metal: JewelleryOptions.metals[2], // Rose Gold
                  gemstone: JewelleryOptions.gemstones[2], // Sapphire
                  bead: JewelleryOptions.beads[2], // Coral Beads
                  pendant: 'Crescent',
                  pattern: 'Filigree',
                  decorations: const {'Sparkles', 'Halo Frame'},
                  motif: 'Lotus',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    Uint8List? pngBytes;
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      pngBytes = data?.buffer.asUint8List();
    });

    expect(pngBytes, isNotNull);
    expect(pngBytes!.length, greaterThan(5000));
    expect(pngBytes![0], 0x89);
    expect(pngBytes![1], 0x50);
    expect(pngBytes![2], 0x4E);
    expect(pngBytes![3], 0x47);
  });

  testWidgets('DesignExportSheet confirms export and invokes share callback', (tester) async {
    Uint8List? capturedBytes;
    DesignExportResult? sharedResult;
    String? sharedName;

    final fakePng = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
    final fakeService = DesignExportService(
      captureBytesOverride: (_) async => fakePng,
      saveBytesOverride: (name, bytes) async {
        capturedBytes = bytes;
        return DesignExportResult(
          filePath: '/mock/orniva_exports/rose_choker.png',
          fileName: 'rose_choker.png',
          byteLength: bytes.length,
        );
      },
      shareFileOverride: (result, name) async {
        sharedResult = result;
        sharedName = name;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showDesignExportSheet(
                context: context,
                designName: 'Rose Gold Choker',
                pieceType: 'Choker',
                craftStyle: 'Polki',
                metal: JewelleryOptions.metals[2],
                gemstone: JewelleryOptions.gemstones[2],
                bead: JewelleryOptions.beads[2],
                pendant: 'Crescent',
                pattern: 'Filigree',
                decorations: const {'Sparkles', 'Halo Frame'},
                motif: 'Lotus',
                service: fakeService,
              ),
              child: const Text('Open Export'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Export'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Export PNG'));
    await tester.pumpAndSettle();

    expect(capturedBytes, fakePng);
    expect(find.text('Export confirmed'), findsOneWidget);
    expect(find.textContaining('rose_choker.png'), findsWidgets);

    await tester.tap(find.text('Share Design'));
    await tester.pumpAndSettle();
    expect(sharedResult?.fileName, 'rose_choker.png');
    expect(sharedName, 'Rose Gold Choker');
  });

  testWidgets('DesignExportSheet shows clear error banner and Retry on failure', (tester) async {
    final failingService = DesignExportService(
      captureBytesOverride: (_) async => Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]),
      saveBytesOverride: (_, _) async {
        throw const DesignExportException('Storage full');
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showDesignExportSheet(
                context: context,
                designName: 'Test Piece',
                pieceType: 'Necklace',
                craftStyle: 'Kundan',
                metal: JewelleryOptions.metals.first,
                gemstone: JewelleryOptions.gemstones.first,
                bead: JewelleryOptions.beads.first,
                pendant: 'Lotus Drop',
                pattern: 'Smooth',
                decorations: const {'Sparkles'},
                motif: 'Lotus',
                service: failingService,
              ),
              child: const Text('Open Export'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Export'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Export PNG'));
    await tester.pumpAndSettle();

    expect(find.text('Storage full'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
