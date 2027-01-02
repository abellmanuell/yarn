import 'package:flutter/foundation.dart';
import 'package:yarn/domain/models/picked_media.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';

/// The signed-in user and who they follow. Notifies listeners when their
/// profile changes, or they follow or unfollow someone.
abstract class UserRepository extends ChangeNotifier {
  User get currentUser;

  /// Also picks up profile changes made on another device.
  Future<ProfileStats> fetchStats();

  Future<void> updateProfile({required String name, required String handle});

  /// Removes the photo when [photo] is null.
  Future<void> setPhoto(PickedMedia? photo);

  Future<bool> isFollowing(User user);

  Future<void> setFollowing(User user, {required bool following});
}
