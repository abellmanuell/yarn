import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';

abstract interface class UserRepository {
  User get currentUser;

  ProfileStats get currentUserStats;
}
