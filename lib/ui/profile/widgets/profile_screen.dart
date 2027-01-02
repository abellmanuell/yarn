import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/core/compact_count.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/core/widgets/story_strip.dart';
import 'package:yarn/ui/post/widgets/post_card.dart';
import 'package:yarn/ui/post/widgets/post_list_view.dart';
import 'package:yarn/ui/profile/view_models/profile_view_model.dart';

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
                        child: Row(
                          children: [
                            _tab(
                              viewModel,
                              .posts,
                              Icons.window_outlined,
                              'Post',
                            ),
                            _tab(
                              viewModel,
                              .mentions,
                              CupertinoIcons.at,
                              'Mention',
                            ),
                          ],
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

  Widget _tab(
    ProfileViewModel viewModel,
    ProfileTab tab,
    IconData icon,
    String label,
  ) {
    final selected = tab == viewModel.tab;
    final color = selected ? YarnColors.ink : YarnColors.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: .opaque,
          onTap: () => viewModel.selectTab(tab),
          child: Container(
            height: 51,
            padding: const .symmetric(horizontal: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? YarnColors.ink : YarnColors.divider,
                  width: 1.2,
                ),
              ),
            ),
            child: FittedBox(
              fit: .scaleDown,
              child: Row(
                children: [
                  Icon(icon, size: 23, color: color),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: .w500,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
    backgroundColor: YarnColors.page,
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
                style: const TextStyle(fontSize: 24, fontWeight: .w600),
              ),
            ),
            Text(
              user.handle,
              style: const TextStyle(fontSize: 16, color: YarnColors.muted),
            ),
            const SizedBox(height: 24),
            _Stats(viewModel.stats),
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

class _Stats extends StatelessWidget {
  const _Stats(this.stats);

  /// Null while loading.
  final ProfileStats? stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const .symmetric(horizontal: pageMargin),
      padding: const .symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: YarnColors.divider),
        ),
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
              style: const TextStyle(fontSize: 20, fontWeight: .w600),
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
