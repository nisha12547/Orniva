import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class DesignExportException implements Exception {
  const DesignExportException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DesignExportResult {
  const DesignExportResult({
    required this.filePath,
    required this.fileName,
    required this.byteLength,
  });

  final String filePath;
  final String fileName;
  final int byteLength;

  String get readableSize {
    final kb = byteLength / 1024;
    if (kb >= 1024) return '${(kb / 1024).toStringAsFixed(2)} MB';
    return '${kb.toStringAsFixed(1)} KB';
  }
}

/// Captures the actual customised [DesignPreviewCanvas] RepaintBoundary as a
/// high-resolution PNG file, saves it locally, and shares via Android Share Sheet.
class DesignExportService {
  const DesignExportService({
    this.captureBytesOverride,
    this.saveBytesOverride,
    this.shareFileOverride,
  });

  final Future<Uint8List> Function(GlobalKey boundaryKey)? captureBytesOverride;
  final Future<DesignExportResult> Function(String designName, Uint8List pngBytes)?
      saveBytesOverride;
  final Future<void> Function(DesignExportResult result, String designName)?
      shareFileOverride;

  /// Converts a user design name into a safe cross-platform filename slug.
  static String buildFileName(String designName, {DateTime? now}) {
    final cleaned = designName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final slug = cleaned.isEmpty ? 'orniva_design' : cleaned;
    final stamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    return '${slug}_$stamp.png';
  }

  /// Rasterizes the widget wrapped in [boundaryKey] into real PNG bytes.
  Future<Uint8List> captureBoundaryPng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    final override = captureBytesOverride;
    if (override != null) {
      return override(boundaryKey);
    }

    final renderObject = boundaryKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      throw const DesignExportException(
        'Preview canvas is not ready yet. Please try again.',
      );
    }

    try {
      final image = await renderObject.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null || byteData.lengthInBytes == 0) {
        throw const DesignExportException('Could not encode design preview as PNG.');
      }
      return byteData.buffer.asUint8List();
    } on DesignExportException {
      rethrow;
    } catch (error) {
      throw DesignExportException('Failed to capture design preview: $error');
    }
  }

  /// Saves PNG bytes into local app storage (`orniva_exports/`).
  Future<DesignExportResult> savePng(String designName, Uint8List pngBytes) async {
    if (pngBytes.isEmpty) {
      throw const DesignExportException('Exported image data is empty.');
    }

    final override = saveBytesOverride;
    if (override != null) {
      return override(designName, pngBytes);
    }

    if (kIsWeb) {
      throw const DesignExportException(
        'Direct file export is supported on Android/desktop builds.',
      );
    }

    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final exportDir = Directory(p.join(docsDir.path, 'orniva_exports'));
      if (!exportDir.existsSync()) {
        await exportDir.create(recursive: true);
      }
      final fileName = buildFileName(designName);
      final file = File(p.join(exportDir.path, fileName));
      await file.writeAsBytes(pngBytes, flush: true);
      return DesignExportResult(
        filePath: file.path,
        fileName: fileName,
        byteLength: pngBytes.length,
      );
    } catch (error) {
      throw DesignExportException('Could not save image to device storage: $error');
    }
  }

  /// Opens the native Android Share Sheet with the exported PNG file.
  Future<void> shareExportedDesign(
    DesignExportResult result,
    String designName,
  ) async {
    final override = shareFileOverride;
    if (override != null) {
      await override(result, designName);
      return;
    }

    try {
      final label = designName.trim().isEmpty ? 'My ORNIVA Design' : designName.trim();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(result.filePath, mimeType: 'image/png')],
          subject: 'ORNIVA Jewellery Design — $label',
          text: 'Created "$label" in ORNIVA Traditional Jewellery Design Studio.',
        ),
      );
    } catch (error) {
      throw DesignExportException('Unable to open share options: $error');
    }
  }
}
