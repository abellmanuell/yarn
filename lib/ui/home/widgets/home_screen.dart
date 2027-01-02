import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/feed.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/core/widgets/poll_while_visible.dart';
import 'package:yarn/ui/core/widgets/soft_icon_button.dart';
import 'package:yarn/ui/core/widgets/story_strip.dart';
import 'package:yarn/ui/messages/widgets/unread_badge.dart';
import 'package:yarn/ui/home/view_models/home_view_model.dart';
import 'package:yarn/ui/home/widgets/yarn_nav_bar.dart';
import 'package:yarn/ui/post/widgets/post_card.dart';
import 'package:yarn/ui/post/widgets/post_list_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _createPost(BuildContext context) async {
    final viewModel = context.read<HomeViewModel>();
    final posted = await Navigator.of(context).push(AppRoutes.createPost());
    if (posted ?? false) viewModel.showNewPost();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final navBottom = safeBottom > 0 ? safeBottom : 16.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: .dark,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: PollWhileVisible(
                interval: const Duration(seconds: 20),
                onPoll: viewModel.refreshUnreadMessages,
                child: Stack(
                  children: [
                    PostListLoader(
                      list: viewModel.posts,
                      onRefresh: viewModel.posts.refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: .only(
                          top: 12,
                          bottom: navBottom + YarnNavBar.height + 16,
                        ),
                        children: [
                          _Header(
                            user: viewModel.currentUser,
                            unreadMessages: viewModel.unreadMessages,
                          ),
                          const SizedBox(height: 20),
                          _FeedTabs(
                            selected: viewModel.feed,
                            onSelect: viewModel.selectFeed,
                          ),
                          const SizedBox(height: 4),
                          StoryStrip(
                            // Start each feed's stories from the beginning.
                            key: ValueKey(viewModel.feed),
                            stories: viewModel.stories,
                            user: viewModel.currentUser,
                            addLabel: 'Your Story',
                          ),
                          const SizedBox(height: 18),
                          const _PostsHeading(),
                          const SizedBox(height: 4),
                          for (final post in viewModel.posts.posts)
                            Padding(
                              padding: const .fromLTRB(10, 0, 10, 8),
                              child: PostCard(post),
                            ),
                          PostListStatus(
                            viewModel.posts,
                            emptyText: switch (viewModel.feed) {
                              .discover => 'No posts yet. Write the first one!',
                              .following =>
                                'Posts from people you follow appear here. Open a '
                                    'post in Discover to follow its author.',
                            },
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: navBottom + YarnNavBar.height,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: .topCenter,
                              end: .bottomCenter,
                              colors: [
                                YarnColors.page.withValues(alpha: 0),
                                YarnColors.page,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 21,
                      right: 21,
                      bottom: navBottom,
                      child: YarnNavBar(
                        onSearch: () => unawaited(
                          Navigator.of(context).push(AppRoutes.search()),
                        ),
                        onCreate: () => unawaited(_createPost(context)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedTabs extends StatelessWidget {
  const _FeedTabs({required this.selected, required this.onSelect});

  final Feed selected;
  final ValueChanged<Feed> onSelect;

  static String _label(Feed feed) => switch (feed) {
    .discover => 'Discover',
    .following => 'Following',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: pageMargin),
      child: Wrap(
        spacing: 21,
        children: [
          for (final feed in Feed.values)
            Semantics(
              button: true,
              selected: feed == selected,
              child: GestureDetector(
                behavior: .opaque,
                onTap: () => onSelect(feed),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: AnimatedDefaultTextStyle(
                      duration: quick,
                      style: DefaultTextStyle.of(context).style.copyWith(
                        fontSize: 20,
                        fontWeight: .w700,
                        color: feed == selected
                            ? YarnColors.ink
                            : YarnColors.muted,
                      ),
                      child: Text(_label(feed)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user, required this.unreadMessages});

  final User user;
  final int unreadMessages;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: pageMargin),
      child: Row(
        children: [
          Semantics(
            label: '3 notifications',
            button: true,
            excludeSemantics: true,
            onTap: () {},
            child: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                backgroundColor: YarnColors.soft,
                foregroundColor: YarnColors.ink,
                minimumSize: const Size(66, 44),
                padding: const .symmetric(horizontal: 13),
                tapTargetSize: .shrinkWrap,
                shape: const StadiumBorder(),
              ),
              child: const Row(
                mainAxisSize: .min,
                children: [
                  Icon(CupertinoIcons.bell_fill, size: 21),
                  SizedBox(width: 6),
                  Text('3', style: TextStyle(fontSize: 18, fontWeight: .w600)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            clipBehavior: .none,
            children: [
              SoftIconButton(
                icon: CupertinoIcons.chat_bubble_2_fill,
                iconSize: 23,
                tooltip: 'Messages',
                onPressed: () =>
                    unawaited(Navigator.of(context).push(AppRoutes.inbox())),
              ),
              if (unreadMessages > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: IgnorePointer(child: UnreadBadge(unreadMessages)),
                ),
            ],
          ),
          const Spacer(),
          Semantics(
            button: true,
            label: 'Your profile',
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(AppRoutes.profile()),
              child: Avatar(user.avatar, size: 44, ring: 2),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostsHeading extends StatelessWidget {
  const _PostsHeading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .only(left: pageMargin, right: 6),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Recent posts',
              style: TextStyle(fontSize: 16, color: YarnColors.muted),
            ),
          ),
          IconButton(
            tooltip: 'Post options',
            onPressed: () {},
            color: YarnColors.muted,
            icon: const Icon(Icons.more_horiz),
          ),
        ],
      ),
    );
  }
}
