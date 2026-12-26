import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sari_sari_tracker/data/services/photo_storage_service.dart';

void main() {
  test('compresses large image on isolate, stores relative path, and prevents traversal',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('sari_sari_photos_');
    try {
      final storage = PhotoStorageService(baseDirectory: tempDir);

      // Build a large 1200x800 PNG in memory
      final largeImage = img.Image(width: 1200, height: 800);
      img.fill(largeImage, color: img.ColorRgb8(0x1B, 0x5E, 0x3A));
      final pngBytes = Uint8List.fromList(img.encodePng(largeImage));

      final saved = await storage.saveCompressedPhoto(pngBytes);
      expect(saved.relativePath, startsWith('photos/'));
      expect(saved.relativePath, endsWith('.jpg'));
      expect(saved.sha256Hash.length, 64);
      expect(await storage.exists(saved.relativePath), isTrue);

      final file = storage.resolveFile(saved.relativePath)!;
      final decoded = img.decodeJpg(await file.readAsBytes())!;
      expect(decoded.width, lessThanOrEqualTo(PhotoStorageService.maxDimensionPx));
      expect(decoded.height, lessThanOrEqualTo(PhotoStorageService.maxDimensionPx));

      // Path traversal must be rejected
      expect(storage.resolveFile('../outside.jpg'), isNull);
      expect(storage.resolveFile('/etc/passwd'), isNull);

      await storage.deletePhoto(saved.relativePath);
      expect(await storage.exists(saved.relativePath), isFalse);
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  });
}
