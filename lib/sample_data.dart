import 'models.dart';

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

const _patagonia = Post(
  author: _nilesh,
  community: 'u8s',
  age: '1h ago',
  text:
      "Discover adventure in patagonia's peaks or serenity provence's "
      '@hamlets – arrival',
  photos: [
    '$_images/stride.jpg',
    '$_images/runner_clouds.jpg',
    '$_images/shoe_blue.jpg',
  ],
);

const discoverPosts = [
  _patagonia,
  Post(
    author: currentUser,
    community: 'trailheads',
    age: '3h ago',
    text: 'Two lakes, one summit and no signal. Thanks for the route @kofi',
    photos: [
      '$_images/alpine_lake.jpg',
      '$_images/hiker.jpg',
      '$_images/snow_peak.jpg',
    ],
  ),
];

const followingPosts = [
  Post(
    author: _kofi,
    community: 'streetlab',
    age: '20m ago',
    text: 'Golden hour laps with @marcus before the park closed',
    photos: [
      '$_images/cap_sky.jpg',
      '$_images/skater.jpg',
      '$_images/shoe_yellow.jpg',
    ],
  ),
  Post(
    author: _amara,
    community: 'movement',
    age: '2h ago',
    text: 'Gravity is only a suggestion. Shot by @tom',
    photos: [
      '$_images/dancer_sky.jpg',
      '$_images/leap.jpg',
      '$_images/stride.jpg',
    ],
  ),
];

const profilePosts = [
  _patagonia,
  Post(
    author: currentUser,
    community: 'runclub',
    age: '1d ago',
    text: 'New pair, same slow pace. See you Sunday @nilesh',
    photos: [
      '$_images/shoe_blue.jpg',
      '$_images/shoe_track.jpg',
      '$_images/shoe_yellow.jpg',
    ],
  ),
];

const profileMentions = [
  Post(
    author: _tom,
    community: 'summits',
    age: '4h ago',
    text: 'Worth every step with @dw_beats',
    photos: [
      '$_images/snow_peak.jpg',
      '$_images/hiker.jpg',
      '$_images/alpine_lake.jpg',
    ],
  ),
];
