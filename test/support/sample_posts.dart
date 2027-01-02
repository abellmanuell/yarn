import 'package:yarn/data/services/sample_data.dart';
import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/domain/models/post.dart';

const _images = 'assets/images';

DateTime _ago({int minutes = 0, int hours = 0, int days = 0}) => DateTime.now()
    .subtract(Duration(minutes: minutes, hours: hours, days: days));

const _skateLine = Video(
  source: 'assets/videos/skate_line.mp4',
  cover: '$_images/skate_line_cover.jpg',
  duration: Duration(seconds: 16),
  aspectRatio: 16 / 9,
);
const _skateJump = Video(
  source: 'assets/videos/skate_jump.mp4',
  cover: '$_images/skate_jump_cover.jpg',
  duration: Duration(seconds: 12),
  aspectRatio: 16 / 9,
);

final _patagonia = Post(
  id: 'patagonia',
  reactionCount: 1284,
  commentCount: 3,
  author: nilesh,
  community: 'u8s',
  createdAt: _ago(hours: 1),
  text:
      "Discover adventure in patagonia's peaks or serenity provence's "
      '@hamlets – arrival',
  media: const [
    Photo('$_images/stride.jpg'),
    Photo('$_images/runner_clouds.jpg'),
    Photo('$_images/shoe_blue.jpg'),
  ],
);

final discoverPosts = [
  _patagonia,
  Post(
    id: 'skate-line',
    reactionCount: 431,
    commentCount: 1,
    author: marcus,
    community: 'streetlab',
    createdAt: _ago(hours: 2),
    text: 'One clean line before the park filled up. Saturday again @kofi?',
    media: const [_skateLine],
  ),
  Post(
    id: 'skate-session',
    reactionCount: 158,
    commentCount: 1,
    author: kofi,
    community: 'streetlab',
    createdAt: _ago(hours: 2),
    text: 'Everything from this morning with @marcus',
    media: const [_skateJump, Photo('$_images/skater.jpg'), _skateLine],
  ),
  Post(
    id: 'two-lakes',
    reactionCount: 312,
    commentCount: 1,
    author: currentUser,
    community: 'trailheads',
    createdAt: _ago(hours: 3),
    text: 'Two lakes, one summit and no signal. Thanks for the route @kofi',
    media: const [
      Photo('$_images/alpine_lake.jpg'),
      Photo('$_images/hiker.jpg'),
      Photo('$_images/snow_peak.jpg'),
      Photo('$_images/runner_clouds.jpg'),
      Photo('$_images/cap_sky.jpg'),
    ],
  ),
];

final followingPosts = [
  Post(
    id: 'golden-hour',
    reactionCount: 96,
    commentCount: 2,
    author: kofi,
    community: 'streetlab',
    createdAt: _ago(minutes: 20),
    text: 'Golden hour laps with @marcus before the park closed',
    media: const [
      Photo('$_images/cap_sky.jpg'),
      Photo('$_images/skater.jpg'),
      Photo('$_images/shoe_yellow.jpg'),
    ],
  ),
  Post(
    id: 'gravity',
    reactionCount: 540,
    commentCount: 1,
    author: amara,
    community: 'movement',
    createdAt: _ago(hours: 2),
    text: 'Gravity is only a suggestion. Shot by @tom',
    media: const [Photo('$_images/dancer_sky.jpg'), Photo('$_images/leap.jpg')],
  ),
];

final profilePosts = [
  _patagonia,
  Post(
    id: 'new-pair',
    reactionCount: 208,
    commentCount: 1,
    author: currentUser,
    community: 'runclub',
    createdAt: _ago(days: 1),
    text: 'New pair, same slow pace. See you Sunday @nilesh',
    media: const [Photo('$_images/shoe_blue.jpg')],
  ),
];

final profileMentions = [
  Post(
    id: 'every-step',
    reactionCount: 77,
    commentCount: 1,
    author: tom,
    community: 'summits',
    createdAt: _ago(hours: 4),
    text: 'Worth every step with @dw_beats',
    media: const [
      Photo('$_images/snow_peak.jpg'),
      Photo('$_images/hiker.jpg'),
      Photo('$_images/alpine_lake.jpg'),
    ],
  ),
];

/// By post id, oldest first.
final sampleComments = <String, List<Comment>>{
  'patagonia': [
    Comment(
      id: 'patagonia-1',
      author: amara,
      createdAt: _ago(minutes: 42),
      text: 'That last ridge looks unreal',
    ),
    Comment(
      id: 'patagonia-2',
      author: kofi,
      createdAt: _ago(minutes: 30),
      text: 'Adding this to the list. @tom are you in?',
    ),
    Comment(
      id: 'patagonia-3',
      author: tom,
      createdAt: _ago(minutes: 12),
      text: 'Already packing',
    ),
  ],
  'skate-line': [
    Comment(
      id: 'skate-line-1',
      author: kofi,
      createdAt: _ago(hours: 1),
      text: 'Smooth. See you Saturday',
    ),
  ],
  'skate-session': [
    Comment(
      id: 'skate-session-1',
      author: amara,
      createdAt: _ago(hours: 2),
      text: 'The second one!',
    ),
  ],
  'two-lakes': [
    Comment(
      id: 'two-lakes-1',
      author: kofi,
      createdAt: _ago(hours: 2),
      text: 'Told you the second lake was worth it',
    ),
  ],
  'golden-hour': [
    Comment(
      id: 'golden-hour-1',
      author: marcus,
      createdAt: _ago(minutes: 15),
      text: 'My legs still hurt',
    ),
    Comment(
      id: 'golden-hour-2',
      author: amara,
      createdAt: _ago(minutes: 8),
      text: 'That light!',
    ),
  ],
  'gravity': [
    Comment(
      id: 'gravity-1',
      author: tom,
      createdAt: _ago(hours: 1),
      text: 'Took eleven tries, worth it',
    ),
  ],
  'new-pair': [
    Comment(
      id: 'new-pair-1',
      author: nilesh,
      createdAt: _ago(hours: 20),
      text: 'Slow pace is still a pace',
    ),
  ],
  'every-step': [
    Comment(
      id: 'every-step-1',
      author: marcus,
      createdAt: _ago(hours: 3),
      text: 'What a view',
    ),
  ],
};
