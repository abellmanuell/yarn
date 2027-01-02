import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/data/services/media_picker_service.dart';
import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/domain/models/user.dart';

class EditProfileViewModel extends ChangeNotifier {
  EditProfileViewModel({required this._users, required this._mediaPicker});

  final UserRepository _users;
  final MediaPickerService _mediaPicker;

  PickedMedia? _newPhoto;
  bool _photoRemoved = false;
  bool _saving = false;
  bool _disposed = false;

  User get user => _users.currentUser;
  bool get saving => _saving;

  /// The photo chosen here, until it's saved.
  PickedMedia? get newPhoto => _newPhoto;

  /// The saved photo, unless it's about to be replaced or removed.
  String? get currentPhoto =>
      _photoRemoved || _newPhoto != null ? null : user.avatar;
  bool get hasPhoto => _newPhoto != null || currentPhoto != null;

  Future<void> choosePhoto() async {
    final photo = await _mediaPicker.pickPhoto();
    if (photo == null || _disposed) return;
    _newPhoto = photo;
    notifyListeners();
  }

  void removePhoto() {
    _newPhoto = null;
    _photoRemoved = true;
    notifyListeners();
  }

  /// Sends only what changed. Throws an `AppException` if it fails; calling it
  /// again carries on from where it stopped.
  Future<void> save({required String name, required String handle}) async {
    if (_saving) return;
    _saving = true;
    notifyListeners();
    try {
      final newName = name.trim();
      final newHandle = '@${handle.trim().replaceFirst('@', '').toLowerCase()}';
      if (newName != user.name || newHandle != user.handle) {
        await _users.updateProfile(name: newName, handle: newHandle);
      }
      if (_newPhoto != null || _photoRemoved && user.avatar != null) {
        await _users.setPhoto(_newPhoto);
      }
    } finally {
      _saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
