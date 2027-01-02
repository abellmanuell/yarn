import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/post_repository.dart';
import 'package:yarn/data/services/media_picker_service.dart';
import 'package:yarn/domain/models/picked_media.dart';

class CreatePostViewModel extends ChangeNotifier {
  CreatePostViewModel({required this._posts, required this._mediaPicker});

  static const maxMedia = 10;
  static const maxTextLength = 2000;

  final PostRepository _posts;
  final MediaPickerService _mediaPicker;

  List<PickedMedia> _media = const [];

  /// Ids of files already sent, so trying again doesn't send them twice.
  final _uploaded = <PickedMedia, String>{};
  String _community = '';
  String _text = '';
  bool _posting = false;
  String? _progress;
  bool _disposed = false;

  /// In the order they will be shown.
  List<PickedMedia> get media => _media;
  bool get posting => _posting;

  /// What's happening while [posting].
  String? get progress => _progress;
  bool get canAddMedia => !_posting && _media.length < maxMedia;
  bool get canPost =>
      !_posting &&
      checkCommunity(_community) == null &&
      (_text.trim().isNotEmpty || _media.isNotEmpty);

  set community(String value) {
    _community = value.trim();
    notifyListeners();
  }

  set text(String value) {
    _text = value;
    notifyListeners();
  }

  /// Returns what's wrong, if anything. Matches the server's rule.
  static String? checkCommunity(String community) =>
      RegExp(r'^[\w-]{2,30}$').hasMatch(community.trim())
      ? null
      : 'Use 2 to 30 letters, numbers, hyphens or underscores';

  Future<void> addMedia() async {
    final picked = await _mediaPicker.pick(limit: maxMedia - _media.length);
    if (_disposed) return;
    _media = [..._media, ...picked];
    notifyListeners();
  }

  void removeMedia(PickedMedia item) {
    _media = [..._media]..remove(item);
    notifyListeners();
  }

  /// Throws an `AppException` if it fails. Calling it again carries on from
  /// where it stopped.
  Future<void> post() async {
    if (!canPost) return;
    _posting = true;
    try {
      for (final (index, item) in _media.indexed) {
        if (_uploaded.containsKey(item)) continue;
        _report('Uploading ${index + 1} of ${_media.length}');
        _uploaded[item] = await _posts.uploadMedia(item);
      }
      _report('Posting');
      await _posts.createPost(
        community: _community,
        text: _text.trim(),
        mediaIds: [for (final item in _media) _uploaded[item]!],
      );
    } finally {
      _posting = false;
      _report(null);
    }
  }

  void _report(String? progress) {
    _progress = progress;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
