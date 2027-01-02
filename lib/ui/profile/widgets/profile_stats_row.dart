import 'package:material_ui/material_ui.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/ui/core/compact_count.dart';
import 'package:yarn/ui/core/theme.dart';

class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow(this.stats, {super.key});

  /// Null while loading.
  final ProfileStats? stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const .symmetric(horizontal: pageMargin),
      padding: const .symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: YarnColors.soft,
        borderRadius: .circular(22),
      ),
      child: Row(
        children: [
          _stat(stats?.posts, 'Post'),
          _stat(stats?.followers, 'Follower'),
          _stat(stats?.following, 'Following'),
        ],
      ),
    );
  }

  Widget _stat(int? value, String label) {
    return Expanded(
      child: FittedBox(
        fit: .scaleDown,
        child: Column(
          children: [
            Text(
              value == null ? '–' : compactCount(value),
              style: const TextStyle(fontSize: 20, fontWeight: .w700),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(fontSize: 14, color: YarnColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
