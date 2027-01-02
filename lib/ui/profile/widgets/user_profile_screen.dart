import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/core/widgets/page_frame.dart';
import 'package:yarn/ui/post/widgets/post_card.dart';
import 'package:yarn/ui/post/widgets/post_list_view.dart';
import 'package:yarn/ui/profile/view_models/user_profile_view_model.dart';
import 'package:yarn/ui/profile/widgets/follow_button.dart';
import 'package:yarn/ui/profile/widgets/profile_stats_row.dart';

/// Somebody else's profile, with ways to follow and message them.
class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<UserProfileViewModel>();
    final user = viewModel.user;
    final following = viewModel.following;

    return PageFrame(
      title: Text(user.handle),
      child: PostListLoader(
        list: viewModel.posts,
        onRefresh: viewModel.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: .only(
            top: 16,
            bottom: MediaQuery.viewPaddingOf(context).bottom + 16,
          ),
          children: [
            Center(child: Avatar(user.avatar, size: 108)),
            const SizedBox(height: 14),
            Padding(
              padding: const .symmetric(horizontal: pageMargin),
              child: Text(
                user.name,
                textAlign: .center,
                style: const TextStyle(fontSize: 24, fontWeight: .w700),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const .symmetric(horizontal: pageMargin),
              child: Row(
                spacing: 10,
                children: [
                  if (following != null)
                    Expanded(
                      child: FollowButton(
                        following: following,
                        onToggle: viewModel.toggleFollowing,
                        height: 48,
                      ),
                    ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => unawaited(
                        Navigator.of(context).push(AppRoutes.chat(user)),
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: YarnColors.brandTint,
                        foregroundColor: YarnColors.mention,
                        minimumSize: const Size(0, 48),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Message'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ProfileStatsRow(viewModel.stats),
            const SizedBox(height: 20),
            for (final post in viewModel.posts.posts)
              Padding(
                padding: const .fromLTRB(10, 0, 10, 10),
                child: PostCard(post),
              ),
            PostListStatus(
              viewModel.posts,
              emptyText: "${user.firstName} hasn't posted yet",
            ),
          ],
        ),
      ),
    );
  }
}
