import 'package:yarn/domain/models/story.dart';
import 'package:yarn/domain/models/user.dart';

/// Stand-ins until the server has stories.
const _images = 'assets/images';

const currentUser = User(
  id: 'dw_beats',
  name: 'Darlene Beats',
  handle: '@dw_beats',
  avatar: '$_images/avatar_darlene.jpg',
);
const nilesh = User(
  id: 'nilesh',
  name: 'Nilesh',
  handle: '@nilesh',
  avatar: '$_images/avatar_nilesh.jpg',
);
const amara = User(
  id: 'amara',
  name: 'Amara',
  handle: '@amara',
  avatar: '$_images/avatar_amara.jpg',
);
const marcus = User(
  id: 'marcus',
  name: 'Marcus',
  handle: '@marcus',
  avatar: '$_images/avatar_marcus.jpg',
);
const tom = User(
  id: 'tom',
  name: 'Tom',
  handle: '@tom',
  avatar: '$_images/avatar_tom.jpg',
);
const kofi = User(
  id: 'kofi',
  name: 'Kofi',
  handle: '@kofi',
  avatar: '$_images/avatar_kofi.jpg',
);

const discoverStories = [
  Story(author: marcus, image: '$_images/shoe_yellow.jpg'),
  Story(author: tom, image: '$_images/stride.jpg'),
  Story(author: amara, image: '$_images/leap.jpg'),
  Story(author: kofi, image: '$_images/shoe_track.jpg'),
  Story(author: nilesh, image: '$_images/alpine_lake.jpg'),
];

const followingStories = [
  Story(author: kofi, image: '$_images/skater.jpg'),
  Story(author: nilesh, image: '$_images/hiker.jpg'),
  Story(author: marcus, image: '$_images/cap_sky.jpg'),
];

const profileStories = [
  Story(author: currentUser, image: '$_images/shoe_track.jpg'),
  Story(author: currentUser, image: '$_images/cap_sky.jpg'),
  Story(author: currentUser, image: '$_images/skater.jpg'),
  Story(author: currentUser, image: '$_images/dancer_sky.jpg'),
];
