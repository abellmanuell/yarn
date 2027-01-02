import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';

/// Somebody else's profile.
class UserProfile {
  const UserProfile({
    required this.user,
    required this.stats,
    required this.followedByMe,
  });

  final User user;
  final ProfileStats stats;
  final bool followedByMe;
}
