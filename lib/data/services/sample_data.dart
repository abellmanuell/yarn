import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/story.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/domain/models/media.dart';

const _images = 'assets/images';

const currentUser = User(
  name: 'Darlene Beats',
  handle: '@dw_beats',
  avatar: '$_images/avatar_darlene.jpg',
);
const _nilesh = User(
  name: 'Nilesh',
  handle: '@nilesh',
  avatar: '$_images/avatar_nilesh.jpg',
);
const _amara = User(
  name: 'Amara',
  handle: '@amara',
  avatar: '$_images/avatar_amara.jpg',
);
const _marcus = User(
  name: 'Marcus',
  handle: '@marcus',
  avatar: '$_images/avatar_marcus.jpg',
);
const _tom = User(
  name: 'Tom',
  handle: '@tom',
  avatar: '$_images/avatar_tom.jpg',
);
const _kofi = User(
  name: 'Kofi',
  handle: '@kofi',
  avatar: '$_images/avatar_kofi.jpg',
);

const currentUserStats = ProfileStats(
  posts: 360,
  followers: 160000,
  following: 140000,
);

const discoverStories = [
  Story(author: _marcus, image: '$_images/shoe_yellow.jpg'),
  Story(author: _tom, image: '$_images/stride.jpg'),
  Story(author: _amara, image: '$_images/leap.jpg'),
  Story(author: _kofi, image: '$_images/shoe_track.jpg'),
  Story(author: _nilesh, image: '$_images/alpine_lake.jpg'),
];

const followingStories = [
  Story(author: _kofi, image: '$_images/skater.jpg'),
  Story(author: _nilesh, image: '$_images/hiker.jpg'),
  Story(author: _marcus, image: '$_images/cap_sky.jpg'),
];

const profileStories = [
  Story(author: currentUser, image: '$_images/shoe_track.jpg'),
  Story(author: currentUser, image: '$_images/cap_sky.jpg'),
  Story(author: currentUser, image: '$_images/skater.jpg'),
  Story(author: currentUser, image: '$_images/dancer_sky.jpg'),
];

const _skateLine = Video(
  asset: 'assets/videos/skate_line.mp4',
  cover: '$_images/skate_line_cover.jpg',
  duration: Duration(seconds: 16),
  aspectRatio: 16 / 9,
);
const _skateJump = Video(
  asset: 'assets/videos/skate_jump.mp4',
  cover: '$_images/skate_jump_cover.jpg',
  duration: Duration(seconds: 12),
  aspectRatio: 16 / 9,
);

const _patagonia = Post(
  id: 'patagonia',
  reactions: 1284,
  comments: [
    Comment(
      author: _amara,
      age: '42m ago',
      text: 'That last ridge looks unreal',
    ),
    Comment(
      author: _kofi,
      age: '30m ago',
      text: 'Adding this to the list. @tom are you in?',
    ),
    Comment(author: _tom, age: '12m ago', text: 'Already packing'),
  ],
  author: _nilesh,
  community: 'u8s',
  age: '1h ago',
  text:
      "Discover adventure in patagonia's peaks or serenity provence's "
      '@hamlets – arrival',
  media: [
    Photo('$_images/stride.jpg'),
    Photo('$_images/runner_clouds.jpg'),
    Photo('$_images/shoe_blue.jpg'),
  ],
);

const discoverPosts = [
  _patagonia,
  Post(
    id: 'skate-line',
    reactions: 431,
    comments: [
      Comment(author: _kofi, age: '1h ago', text: 'Smooth. See you Saturday'),
    ],
    author: _marcus,
    community: 'streetlab',
    age: '2h ago',
    text: 'One clean line before the park filled up. Saturday again @kofi?',
    media: [_skateLine],
  ),
  Post(
    id: 'skate-session',
    reactions: 158,
    comments: [Comment(author: _amara, age: '2h ago', text: 'The second one!')],
    author: _kofi,
    community: 'streetlab',
    age: '2h ago',
    text: 'Everything from this morning with @marcus',
    media: [_skateJump, Photo('$_images/skater.jpg'), _skateLine],
  ),
  Post(
    id: 'two-lakes',
    reactions: 312,
    comments: [
      Comment(
        author: _kofi,
        age: '2h ago',
        text: 'Told you the second lake was worth it',
      ),
    ],
    author: currentUser,
    community: 'trailheads',
    age: '3h ago',
    text: 'Two lakes, one summit and no signal. Thanks for the route @kofi',
    media: [
      Photo('$_images/alpine_lake.jpg'),
      Photo('$_images/hiker.jpg'),
      Photo('$_images/snow_peak.jpg'),
      Photo('$_images/runner_clouds.jpg'),
      Photo('$_images/cap_sky.jpg'),
    ],
  ),
];

const followingPosts = [
  Post(
    id: 'golden-hour',
    reactions: 96,
    comments: [
      Comment(author: _marcus, age: '15m ago', text: 'My legs still hurt'),
      Comment(author: _amara, age: '8m ago', text: 'That light!'),
    ],
    author: _kofi,
    community: 'streetlab',
    age: '20m ago',
    text: 'Golden hour laps with @marcus before the park closed',
    media: [
      Photo('$_images/cap_sky.jpg'),
      Photo('$_images/skater.jpg'),
      Photo('$_images/shoe_yellow.jpg'),
    ],
  ),
  Post(
    id: 'gravity',
    reactions: 540,
    comments: [
      Comment(author: _tom, age: '1h ago', text: 'Took eleven tries, worth it'),
    ],
    author: _amara,
    community: 'movement',
    age: '2h ago',
    text: 'Gravity is only a suggestion. Shot by @tom',
    media: [Photo('$_images/dancer_sky.jpg'), Photo('$_images/leap.jpg')],
  ),
];

const profilePosts = [
  _patagonia,
  Post(
    id: 'new-pair',
    reactions: 208,
    comments: [
      Comment(
        author: _nilesh,
        age: '20h ago',
        text: 'Slow pace is still a pace',
      ),
    ],
    author: currentUser,
    community: 'runclub',
    age: '1d ago',
    text: 'New pair, same slow pace. See you Sunday @nilesh',
    media: [Photo('$_images/shoe_blue.jpg')],
  ),
];

const profileMentions = [
  Post(
    id: 'every-step',
    reactions: 77,
    comments: [Comment(author: _marcus, age: '3h ago', text: 'What a view')],
    author: _tom,
    community: 'summits',
    age: '4h ago',
    text: 'Worth every step with @dw_beats',
    media: [
      Photo('$_images/snow_peak.jpg'),
      Photo('$_images/hiker.jpg'),
      Photo('$_images/alpine_lake.jpg'),
    ],
  ),
];
