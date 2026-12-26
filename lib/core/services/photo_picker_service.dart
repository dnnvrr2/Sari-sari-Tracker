import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:image_picker/image_picker.dart';

enum PhotoPickChoice { camera, gallery, file }

/// Platform-aware photo picker:
/// - Android / iOS: camera or gallery via `image_picker`
/// - Windows / macOS / Linux: native file picker via `file_selector`
class PhotoPickerService {
  PhotoPickerService({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  bool get isMobilePlatform => Platform.isAndroid || Platform.isIOS;

  Future<Uint8List?> pickImageBytes(PhotoPickChoice choice) async {
    if (choice == PhotoPickChoice.file || !isMobilePlatform) {
      const typeGroup = XTypeGroup(
        label: 'images',
        extensions: <String>['jpg', 'jpeg', 'png', 'webp', 'bmp'],
      );
      final file = await openFile(acceptedTypeGroups: const [typeGroup]);
      if (file == null) return null;
      return file.readAsBytes();
    }

    final source = choice == PhotoPickChoice.camera
        ? ImageSource.camera
        : ImageSource.gallery;
    final picked = await _imagePicker.pickImage(
      source: source,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 90,
    );
    if (picked == null) return null;
    return picked.readAsBytes();
  }
}
