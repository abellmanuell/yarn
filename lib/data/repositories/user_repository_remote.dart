import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/data/services/api_client.dart';
import 'package:yarn/data/services/api_json.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';

class UserRepositoryRemote extends UserRepository {
  UserRepositoryRemote({required this._api, required this.currentUser});

  final ApiClient _api;

  @override
  final User currentUser;

  @override
  Future<ProfileStats> fetchStats() async {
    final json = await _api.send('GET', '/users/me');
    return statsFromJson(json['stats'] as Json);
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
