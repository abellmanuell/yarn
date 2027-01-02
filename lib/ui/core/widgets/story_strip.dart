import 'package:material_ui/material_ui.dart';
import 'package:yarn/domain/models/story.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/app_image.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';

/// A horizontal row of stories, starting with a tile for adding your own.
class StoryStrip extends StatelessWidget {
  const StoryStrip({
    super.key,
    required this.stories,
    required this.user,
    required this.addLabel,
    this.showAuthors = true,
  });

  final List<Story> stories;
  final User user;
  final String addLabel;
  final bool showAuthors;

  static const _tileWidth = 80.0;
  static const _tileHeight = 101.0;
  static final _radius = BorderRadius.circular(16);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _tileHeight,
      child: ListView.separated(
        scrollDirection: .horizontal,
        padding: const .symmetric(horizontal: pageMargin),
        itemCount: stories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) => SizedBox(
          width: _tileWidth,
          child: index == 0 ? _addTile() : _storyTile(stories[index - 1]),
        ),
      ),
    );
  }

  Widget _addTile() {
    return Semantics(
      button: true,
      child: Material(
        color: YarnColors.soft,
        borderRadius: _radius,
        child: InkWell(
          borderRadius: _radius,
          onTap: () {},
          child: Padding(
            padding: const .fromLTRB(6, 13, 6, 6),
            child: Column(
              children: [
                SizedBox(
                  width: 54,
                  height: 64,
                  child: Stack(
                    alignment: .topCenter,
                    children: [
                      Avatar(user.avatar, size: 54),
                      const Positioned(bottom: 0, child: _PlusBadge()),
                    ],
                  ),
                ),
                Expanded(
                  child: FittedBox(
                    fit: .scaleDown,
                    child: Text(
                      addLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: YarnColors.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _storyTile(Story story) {
    return Semantics(
      image: true,
      label: 'Story by ${story.author.firstName}',
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          fit: .expand,
          children: [
            AppImage(story.image),
            if (showAuthors)
              Positioned(
                left: 5,
                top: 5,
                child: Avatar(story.author.avatar, size: 28, ring: 2),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlusBadge extends StatelessWidget {
  const _PlusBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 25,
      height: 25,
      decoration: BoxDecoration(
        color: YarnColors.accent,
        shape: .circle,
        border: .all(color: Colors.white, width: 1.5),
      ),
      child: const Icon(Icons.add, size: 16, color: YarnColors.onAccent),
    );
  }
}
