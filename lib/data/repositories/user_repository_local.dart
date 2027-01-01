import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/data/services/sample_data.dart' as sample;
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';

/// Serves the bundled sample user.
class UserRepositoryLocal implements UserRepository {
  const UserRepositoryLocal();

  @override
  User get currentUser => sample.currentUser;

  @override
  ProfileStats get currentUserStats => sample.currentUserStats;
}
