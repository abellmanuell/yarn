import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/core/widgets/segmented_tabs.dart';
import 'package:yarn/ui/core/widgets/story_strip.dart';
import 'package:yarn/ui/post/widgets/post_card.dart';
import 'package:yarn/ui/post/widgets/post_list_view.dart';
import 'package:yarn/ui/profile/view_models/profile_view_model.dart';
import 'package:yarn/ui/profile/widgets/profile_stats_row.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProfileViewModel>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: .dark,
      child: Scaffold(
        body: Column(
          children: [
            // Keeps scrolled content out from under the status bar.
            Container(
              height: MediaQuery.viewPaddingOf(context).top,
              color: YarnColors.page,
            ),
            Expanded(
              child: PostListLoader(
                list: viewModel.posts,
                onRefresh: viewModel.refresh,
                child: ListView(
                  // No bounce: it would open a gap below the status bar strip.
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  padding: .only(
                    bottom: MediaQuery.viewPaddingOf(context).bottom + 16,
                  ),
                  children: [
                    _ProfilePanel(viewModel),
                    _centered(
                      Padding(
                        padding: const .fromLTRB(pageMargin, 8, pageMargin, 20),
                        child: SegmentedTabs<ProfileTab>(
                          tabs: const [
                            (
                              value: .posts,
                              icon: Icons.window_outlined,
                              label: 'Post',
                            ),
                            (
                              value: .mentions,
                              icon: CupertinoIcons.at,
                              label: 'Mention',
                            ),
                          ],
                          selected: viewModel.tab,
                          onSelect: viewModel.selectTab,
                        ),
                      ),
                    ),
                    for (final post in viewModel.posts.posts)
                      _centered(
                        Padding(
                          padding: const .fromLTRB(
                            pageMargin,
                            0,
                            pageMargin,
                            8,
                          ),
                          child: PostCard(post),
                        ),
                      ),
                    PostListStatus(
                      viewModel.posts,
                      emptyText: switch (viewModel.tab) {
                        .posts => "You haven't posted yet",
                        .mentions => 'Nobody has mentioned you yet',
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _centered(Widget child) {
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxContentWidth),
      child: child,
    ),
  );
}

/// Everything above the tabs: header, identity, stats and stories.
class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel(this.viewModel);

  final ProfileViewModel viewModel;

  Future<void> _showMenu(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListTile(
        leading: const Icon(CupertinoIcons.square_arrow_right),
        title: const Text('Sign out'),
        onTap: () {
          Navigator.of(context).pop();
          unawaited(viewModel.signOut());
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final user = viewModel.user;
    return Padding(
      padding: const .only(top: 12, bottom: 16),
      child: _centered(
        Column(
          children: [
            _Header(user: user, onMenu: () => unawaited(_showMenu(context))),
            const SizedBox(height: 32),
            Avatar(user.avatar, size: 118),
            const SizedBox(height: 16),
            Padding(
              padding: const .symmetric(horizontal: pageMargin),
              child: Text(
                user.name,
                textAlign: .center,
                style: const TextStyle(fontSize: 24, fontWeight: .w700),
              ),
            ),
            Text(
              user.handle,
              style: const TextStyle(fontSize: 16, color: YarnColors.muted),
            ),
            const SizedBox(height: 24),
            ProfileStatsRow(viewModel.stats),
            const SizedBox(height: 24),
            StoryStrip(
              stories: viewModel.stories,
              user: user,
              addLabel: 'Add Story',
              showAuthors: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user, required this.onMenu});

  final User user;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .only(left: pageMargin, right: 8),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: .centerLeft,
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () {},
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Row(
                      mainAxisSize: .min,
                      children: [
                        Flexible(
                          child: Text(
                            user.firstName,
                            overflow: .ellipsis,
                            style: const TextStyle(
                              fontSize: 17.5,
                              fontWeight: .w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        const Icon(CupertinoIcons.chevron_down, size: 15),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: () =>
                unawaited(Navigator.of(context).push(AppRoutes.editProfile())),
            style: TextButton.styleFrom(
              backgroundColor: YarnColors.soft,
              foregroundColor: YarnColors.ink,
              minimumSize: const Size(66, 44),
              tapTargetSize: .shrinkWrap,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontFamily: 'Figtree',
                fontSize: 16,
                fontWeight: .w600,
              ),
            ),
            child: const Text('Edit'),
          ),
          const SizedBox(width: 11),
          IconButton(
            tooltip: 'Menu',
            onPressed: onMenu,
            color: YarnColors.ink,
            icon: const Icon(CupertinoIcons.equal, size: 28),
          ),
        ],
      ),
    );
  }
}
