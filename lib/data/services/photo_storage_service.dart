import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../../core/utils/uuid_utils.dart';

class SavedPhotoResult {
  const SavedPhotoResult({
    required this.relativePath,
    required this.sha256Hash,
    required this.fileSizeBytes,
  });

  /// Portable relative path stored in SQLite (e.g., `photos/<uuid>.jpg`).
  final String relativePath;

  /// SHA-256 hex digest of the compressed JPEG bytes (for deduplicated sync).
  final String sha256Hash;

  final int fileSizeBytes;
}

/// Manages compressed item photo storage inside `<baseDir>/photos/`.
///
/// Images are resized and JPEG-compressed inside an [Isolate] to keep UI frames
/// responsive and RAM usage low on 2GB–3GB Android phones.
class PhotoStorageService {
  PhotoStorageService({required Directory baseDirectory})
      : _baseDirectory = baseDirectory;

  static const String photosFolderName = 'photos';
  static const int maxDimensionPx = 640;
  static const int jpegQuality = 78;

  final Directory _baseDirectory;

  Directory get photosDirectory =>
      Directory(p.join(_baseDirectory.path, photosFolderName));

  /// Resolves a stored relative path (e.g. `photos/abc.jpg`) to an absolute [File].
  /// Returns `null` if [relativePath] is null/empty or attempts path traversal.
  File? resolveFile(String? relativePath) {
    if (relativePath == null || relativePath.trim().isEmpty) return null;
    final normalized = p.posix.normalize(relativePath.replaceAll('\\', '/'));
    if (normalized.startsWith('..') || p.isAbsolute(normalized)) {
      return null;
    }
    final segments = normalized.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    return File(p.joinAll([_baseDirectory.path, ...segments]));
  }

  /// Compresses raw image bytes on a background isolate and writes a JPEG file
  /// into `<baseDir>/photos/<uuid>.jpg`.
  Future<SavedPhotoResult> saveCompressedPhoto(Uint8List rawBytes) async {
    final compressed = await Isolate.run(
      () => _compressToJpeg(rawBytes, maxDimensionPx, jpegQuality),
    );
    return savePrecompressedBytes(compressed);
  }

  /// Compresses an image file from disk and saves it under `<baseDir>/photos/`.
  Future<SavedPhotoResult> saveCompressedPhotoFromFile(File sourceFile) async {
    final bytes = await sourceFile.readAsBytes();
    return saveCompressedPhoto(bytes);
  }

  /// Writes already-compressed JPEG bytes (e.g. received from Local Sync)
  /// to either a specific [relativePath] or a new generated UUID path.
  Future<SavedPhotoResult> savePrecompressedBytes(
    Uint8List jpegBytes, {
    String? relativePath,
  }) async {
    await photosDirectory.create(recursive: true);
    final relPath = relativePath ?? '$photosFolderName/${UuidUtils.newId()}.jpg';
    final target = resolveFile(relPath);
    if (target == null) {
      throw ArgumentError('Invalid photo relative path: $relPath');
    }
    await target.parent.create(recursive: true);
    await target.writeAsBytes(jpegBytes, flush: true);
    final hash = sha256.convert(jpegBytes).toString();
    return SavedPhotoResult(
      relativePath: relPath.replaceAll('\\', '/'),
      sha256Hash: hash,
      fileSizeBytes: jpegBytes.length,
    );
  }

  Future<bool> exists(String? relativePath) async {
    final file = resolveFile(relativePath);
    if (file == null) return false;
    return file.exists();
  }

  Future<void> deletePhoto(String? relativePath) async {
    final file = resolveFile(relativePath);
    if (file != null && await file.exists()) {
      await file.delete();
    }
  }
}

Uint8List _compressToJpeg(Uint8List input, int maxDim, int quality) {
  final decoded = img.decodeImage(input);
  if (decoded == null) {
    throw const FormatException('Unsupported or corrupted image file.');
  }

  final baked = img.bakeOrientation(decoded);
  img.Image resized = baked;
  if (baked.width > maxDim || baked.height > maxDim) {
    if (baked.width >= baked.height) {
      resized = img.copyResize(
        baked,
        width: maxDim,
        interpolation: img.Interpolation.linear,
      );
    } else {
      resized = img.copyResize(
        baked,
        height: maxDim,
        interpolation: img.Interpolation.linear,
      );
    }
  }

  return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
}
