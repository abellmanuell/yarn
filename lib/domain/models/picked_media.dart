import 'dart:typed_data';

/// A photo or video chosen on this device, not yet uploaded.
abstract interface class PickedMedia {
  bool get isVideo;

  Future<int> length();

  /// Can be called again if an upload has to be repeated.
  Stream<List<int>> openRead();

  Future<Uint8List> readAsBytes();
}
