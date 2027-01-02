import 'package:flutter/foundation.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';

/// The signed-in user and who they follow. Notifies listeners when they follow
/// or unfollow someone.
abstract class UserRepository extends ChangeNotifier {
  User get currentUser;

  Future<ProfileStats> fetchStats();

  Future<bool> isFollowing(User user);

  Future<void> setFollowing(User user, {required bool following});
}
