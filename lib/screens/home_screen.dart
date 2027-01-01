import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../sample_data.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/post_card.dart';
import '../widgets/story_strip.dart';
import '../widgets/yarn_nav_bar.dart';
import 'profile_screen.dart';

enum _Feed {
  discover('Discover'),
  following('Following');

  const _Feed(this.label);

  final String label;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _Feed _feed = .discover;

  @override
  Widget build(BuildContext context) {
    final discover = _feed == .discover;
    final posts = discover ? discoverPosts : followingPosts;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final navBottom = safeBottom > 0 ? safeBottom : 16.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: .dark,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: mintGradient(end: YarnColors.page, stop: 0.42),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxContentWidth),
                child: Stack(
                  children: [
                    ListView(
                      padding: .only(
                        top: 12,
                        bottom: navBottom + YarnNavBar.height + 16,
                      ),
                      children: [
                        const _Header(),
                        const SizedBox(height: 20),
                        _feedTabs(),
                        const SizedBox(height: 4),
                        StoryStrip(
                          // Start each feed's stories from the beginning.
                          key: ValueKey(_feed),
                          stories: discover
                              ? discoverStories
                              : followingStories,
                          user: currentUser,
                          addLabel: 'Your Story',
                        ),
                        const SizedBox(height: 18),
                        const _PostsHeading(),
                        const SizedBox(height: 4),
                        for (final post in posts)
                          Padding(
                            padding: const .fromLTRB(10, 0, 10, 8),
                            child: PostCard(post),
                          ),
                      ],
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: navBottom + YarnNavBar.height,
                      child: const IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: .topCenter,
                              end: .bottomCenter,
                              colors: [Color(0x00F3F7F6), YarnColors.page],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 21,
                      right: 21,
                      bottom: navBottom,
                      child: const YarnNavBar(),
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

  Widget _feedTabs() {
    return Padding(
      padding: const .symmetric(horizontal: pageMargin),
      child: Wrap(
        spacing: 21,
        children: [
          for (final feed in _Feed.values)
            Semantics(
              button: true,
              selected: feed == _feed,
              child: GestureDetector(
                behavior: .opaque,
                onTap: () => setState(() => _feed = feed),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      feed.label,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: .w600,
                        color: feed == _feed
                            ? YarnColors.ink
                            : YarnColors.muted,
                      ),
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
  const _Header();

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
                backgroundColor: Colors.white,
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
          IconButton(
            tooltip: 'Messages',
            onPressed: () {},
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFBDC4C2),
              fixedSize: const Size.square(44),
              tapTargetSize: .shrinkWrap,
            ),
            icon: const Icon(CupertinoIcons.ellipses_bubble_fill, size: 22),
          ),
          const Spacer(),
          Semantics(
            button: true,
            label: 'Your profile',
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
              ),
              child: Avatar(currentUser.avatar, size: 44, ring: 2),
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
              'Recently Post',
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
