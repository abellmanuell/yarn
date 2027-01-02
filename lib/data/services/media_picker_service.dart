import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:yarn/domain/models/picked_media.dart';

/// Wraps the platform's photo picker.
class MediaPickerService {
  const MediaPickerService();

  /// Returns null if cancelled.
  Future<PickedMedia?> pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: .gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 90,
      requestFullMetadata: false,
    );
    return file == null ? null : _PickedFile(file);
  }

  /// Returns up to [limit] photos and videos, or none if cancelled.
  Future<List<PickedMedia>> pick({required int limit}) async {
    final picker = ImagePicker();
    // Resizing also turns HEIC photos, which the server can't read, into JPEG.
    const side = 2048.0;
    const quality = 85;
    // The platform picker only accepts a limit of two or more.
    final files = limit == 1
        ? [
            ?await picker.pickMedia(
              maxWidth: side,
              maxHeight: side,
              imageQuality: quality,
              requestFullMetadata: false,
            ),
          ]
        : await picker.pickMultipleMedia(
            maxWidth: side,
            maxHeight: side,
            imageQuality: quality,
            limit: limit,
            requestFullMetadata: false,
          );
    // Some Android versions ignore the limit.
    return [for (final file in files.take(limit)) _PickedFile(file)];
  }
}

class _PickedFile implements PickedMedia {
  const _PickedFile(this._file);

  final XFile _file;

  static final _videoName = RegExp(
    r'\.(mp4|mov|m4v|webm|mkv|3gp|avi)$',
    caseSensitive: false,
  );

  @override
  bool get isVideo =>
      _file.mimeType?.startsWith('video/') ?? _videoName.hasMatch(_file.name);

  @override
  Future<int> length() => _file.length();

  @override
  Stream<List<int>> openRead() => _file.openRead();

  @override
  Future<Uint8List> readAsBytes() => _file.readAsBytes();
}
