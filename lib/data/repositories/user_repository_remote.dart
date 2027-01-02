import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/data/services/api_client.dart';
import 'package:yarn/data/services/api_json.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';

class UserRepositoryRemote extends UserRepository {
  UserRepositoryRemote({
    required this._api,
    required this._currentUser,
    required this._onUserChanged,
  });

  final ApiClient _api;

  /// Told about changes, so they're remembered after a restart.
  final void Function(User user) _onUserChanged;
  User _currentUser;

  @override
  User get currentUser => _currentUser;

  @override
  Future<ProfileStats> fetchStats() async {
    final json = await _api.send('GET', '/users/me');
    _update(json);
    return statsFromJson(json['stats'] as Json);
  }

  @override
  Future<void> updateProfile({
    required String name,
    required String handle,
  }) async => _update(
    await _api.send(
      'PATCH',
      '/users/me',
      body: {'name': name, 'handle': handle},
    ),
  );

  @override
  Future<void> setPhoto(PickedMedia? photo) async {
    const path = '/users/me/avatar';
    _update(
      photo == null
          ? await _api.send('DELETE', path)
          : await _api.upload(
              path,
              method: 'PUT',
              contentType: 'image/jpeg',
              length: await photo.length(),
              open: photo.openRead,
            ),
    );
  }

  void _update(Json json) {
    final user = userFromJson(json['user'] as Json);
    final User(:name, :handle, :avatar) = _currentUser;
    if (user.name == name && user.handle == handle && user.avatar == avatar) {
      return;
    }
    _currentUser = user;
    _onUserChanged(user);
    notifyListeners();
  }

  @override
  Future<bool> isFollowing(User user) async {
    final json = await _api.send('GET', '/users/${bareHandle(user)}');
    return json['followedByMe'] as bool;
  }

  @override
  Future<void> setFollowing(User user, {required bool following}) async {
    final path = '/users/${bareHandle(user)}/follow';
    await _api.send(following ? 'PUT' : 'DELETE', path);
    notifyListeners();
  }
}
