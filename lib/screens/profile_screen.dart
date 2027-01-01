import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../sample_data.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/post_card.dart';
import '../widgets/story_strip.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _showMentions = false;

  @override
  Widget build(BuildContext context) {
    final posts = _showMentions ? profileMentions : profilePosts;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: .dark,
      child: Scaffold(
        body: Column(
          children: [
            // Keeps scrolled content out from under the status bar.
            Container(
              height: MediaQuery.viewPaddingOf(context).top,
              color: YarnColors.mint,
            ),
            Expanded(
              child: ListView(
                // No bounce: it would open a gap below the mint strip.
                physics: const ClampingScrollPhysics(),
                padding: .only(
                  bottom: MediaQuery.viewPaddingOf(context).bottom + 16,
                ),
                children: [
                  const _ProfilePanel(),
                  _centered(
                    Padding(
                      padding: const .fromLTRB(pageMargin, 8, pageMargin, 20),
                      child: Row(
                        children: [
                          _tab(Icons.window_outlined, 'Post', false),
                          _tab(CupertinoIcons.at, 'Mention', true),
                        ],
                      ),
                    ),
                  ),
                  for (final post in posts)
                    _centered(
                      Padding(
                        padding: const .fromLTRB(pageMargin, 0, pageMargin, 8),
                        child: PostCard(post),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(IconData icon, String label, bool mentions) {
    final selected = mentions == _showMentions;
    final color = selected ? YarnColors.ink : YarnColors.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: .opaque,
          onTap: () => setState(() => _showMentions = mentions),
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

/// The white panel above the tabs: header, identity, stats and stories.
class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: mintGradient(end: Colors.white, stop: 0.5),
        borderRadius: const .vertical(bottom: .circular(20)),
      ),
      padding: const .only(top: 12, bottom: 29),
      child: _centered(
        Column(
          children: [
            const _Header(),
            const SizedBox(height: 32),
            Avatar(currentUser.avatar, size: 118),
            const SizedBox(height: 16),
            Padding(
              padding: const .symmetric(horizontal: pageMargin),
              child: Text(
                currentUser.name,
                textAlign: .center,
                style: const TextStyle(fontSize: 24, fontWeight: .w600),
              ),
            ),
            Text(
              currentUser.handle,
              style: const TextStyle(fontSize: 16, color: YarnColors.muted),
            ),
            const SizedBox(height: 24),
            const _Stats(),
            const SizedBox(height: 24),
            StoryStrip(
              stories: profileStories,
              user: currentUser,
              addLabel: 'Add Story',
              addTileColor: YarnColors.tile,
              showAuthors: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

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
                            currentUser.firstName,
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
            onPressed: () {},
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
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
            onPressed: () {},
            color: YarnColors.ink,
            icon: const Icon(CupertinoIcons.equal, size: 28),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats();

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
          _stat('360', 'Post'),
          _stat('160k', 'Follower'),
          _stat('140k', 'Following'),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: FittedBox(
        fit: .scaleDown,
        child: Column(
          children: [
            Text(
              value,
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
