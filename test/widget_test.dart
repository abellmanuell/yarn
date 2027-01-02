import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yarn/data/services/sample_data.dart' as sample;
import 'package:yarn/ui/core/widgets/confirm_dialog.dart';
import 'package:yarn/ui/core/widgets/user_tile.dart';
import 'package:yarn/ui/home/widgets/home_screen.dart';
import 'package:yarn/ui/messages/widgets/chat_screen.dart';
import 'package:yarn/ui/messages/widgets/unread_badge.dart';
import 'package:yarn/ui/profile/widgets/user_profile_screen.dart';
import 'package:yarn/ui/post/widgets/post_details_screen.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/profile/widgets/edit_profile_screen.dart';
import 'package:yarn/ui/profile/widgets/profile_screen.dart';
import 'package:yarn/ui/post/widgets/comments.dart';
import 'package:yarn/ui/post/widgets/post_card.dart';

import 'support/fakes.dart';

void main() {
  setUpAll(() async {
    // Real glyph widths; the default test font is far wider.
    final loader = FontLoader('Figtree')
      ..addFont(rootBundle.load('assets/fonts/Figtree.ttf'));
    await loader.load();
  });

  void usePhone(WidgetTester tester, {double width = 393, double scale = 1}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 852);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Your profile'));
    await tester.pumpAndSettle();
  }

  testWidgets('home shows the discover feed', (tester) async {
    usePhone(tester);
    await pumpYarn(tester);

    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Your Story'), findsOneWidget);
    expect(find.text('Nilesh'), findsOneWidget);
    expect(find.byTooltip('Create post'), findsOneWidget);
  });

  testWidgets('following tab swaps the feed', (tester) async {
    usePhone(tester);
    await pumpYarn(tester);

    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(find.text('Kofi'), findsOneWidget);
    expect(find.text('Nilesh'), findsNothing);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Nilesh'), findsOneWidget);
  });

  testWidgets('avatar opens the profile and back returns', (tester) async {
    usePhone(tester);
    await pumpYarn(tester);
    await openProfile(tester);

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Darlene Beats'), findsOneWidget);
    expect(find.text('160k'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('mention tab swaps the profile posts', (tester) async {
    usePhone(tester);
    await pumpYarn(tester);
    await openProfile(tester);
    expect(find.text('Nilesh'), findsOneWidget);

    await tester.tap(find.text('Mention'));
    await tester.pumpAndSettle();
    expect(find.text('Tom'), findsOneWidget);
    expect(find.text('Nilesh'), findsNothing);
  });

  testWidgets('tapping a home post opens that post', (tester) async {
    usePhone(tester);
    await pumpYarn(tester);
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kofi'));
    await tester.pumpAndSettle();

    final details = find.byType(PostDetailsScreen);
    expect(details, findsOneWidget);
    expect(
      find.descendant(of: details, matching: find.text('Kofi')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Photo 1 of 3'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Photo 2 of 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(details, findsNothing);
    // Home keeps the feed that was open.
    expect(find.text('Kofi'), findsOneWidget);
  });

  testWidgets('tapping a profile post opens it and returns', (tester) async {
    usePhone(tester);
    await pumpYarn(tester);
    await openProfile(tester);
    await tester.tap(find.text('Nilesh'));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  Finder inFirstCard(Finder finder) =>
      find.descendant(of: find.byType(PostCard).first, matching: finder);

  testWidgets('tapping react toggles a heart without opening the post', (
    tester,
  ) async {
    usePhone(tester);
    await pumpYarn(tester);
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();

    await tester.tap(inFirstCard(find.text('96')));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsNothing);
    expect(inFirstCard(find.text('❤️')), findsOneWidget);

    await tester.tap(inFirstCard(find.text('97')));
    await tester.pumpAndSettle();
    expect(inFirstCard(find.text('❤️')), findsNothing);
    expect(inFirstCard(find.text('96')), findsOneWidget);
  });

  testWidgets('long-press picks a reaction, shared with details', (
    tester,
  ) async {
    usePhone(tester);
    await pumpYarn(tester);
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();

    await tester.longPress(inFirstCard(find.text('96')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('🔥'));
    await tester.pumpAndSettle();
    expect(inFirstCard(find.text('🔥')), findsOneWidget);
    expect(inFirstCard(find.text('97')), findsOneWidget);

    await tester.tap(find.text('Kofi'));
    await tester.pumpAndSettle();
    final details = find.byType(PostDetailsScreen);
    expect(
      find.descendant(of: details, matching: find.text('🔥')),
      findsOneWidget,
    );
  });

  testWidgets('comment button opens the box and a comment is added', (
    tester,
  ) async {
    usePhone(tester);
    await pumpYarn(tester);
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    await tester.tap(inFirstCard(find.text('2')));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isTrue);
    expect(find.text('That light!').hitTestable(), findsOneWidget);

    // Blank comments cannot be sent.
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pumpAndSettle();
    expect(find.byType(CommentTile), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'Next time invite me');
    await tester.pump();
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pumpAndSettle();
    expect(find.text('Next time invite me').hitTestable(), findsOneWidget);
    expect(field.controller!.text, isEmpty);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(inFirstCard(find.text('3')), findsOneWidget);
  });

  testWidgets('save toggles and share sends the post text', (tester) async {
    usePhone(tester);
    final shared = <MethodCall>[];
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      shared.add(call);
      return 'done';
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await pumpYarn(tester);
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();

    await tester.tap(inFirstCard(find.byTooltip('Save')));
    await tester.pumpAndSettle();
    expect(inFirstCard(find.byTooltip('Remove from saved')), findsOneWidget);

    await tester.tap(inFirstCard(find.byTooltip('Share')));
    await tester.pumpAndSettle();
    expect(shared.single.arguments.toString(), contains('Golden hour laps'));
  });

  testWidgets('signs in, and signing out goes back from any screen', (
    tester,
  ) async {
    usePhone(tester);
    await pumpYarn(tester, auth: FakeAuthRepository());
    expect(find.byType(HomeScreen), findsNothing);

    Future<void> signIn(String password) async {
      await tester.enterText(find.byType(TextFormField).at(1), password);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
    }

    await signIn('');
    expect(find.text('Enter your email address'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'd@example.com');
    await signIn('wrong');
    expect(find.text('Wrong email or password'), findsOneWidget);
    await signIn(FakeAuthRepository.password);
    expect(find.byType(HomeScreen), findsOneWidget);

    await openProfile(tester);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('signs up, with a placeholder for the missing photo', (
    tester,
  ) async {
    usePhone(tester);
    await pumpYarn(tester, auth: FakeAuthRepository());
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ama Mensah');
    await tester.enterText(fields.at(1), 'a b');
    await tester.enterText(fields.at(2), 'ama@example.com');
    await tester.enterText(fields.at(3), 'short');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Use 3 to 30'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);

    await tester.enterText(fields.at(1), 'ama');
    await tester.enterText(fields.at(3), 'long enough');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await openProfile(tester);
    expect(find.text('Ama Mensah'), findsOneWidget);
    expect(find.text('@ama'), findsOneWidget);
  });

  testWidgets('offline shows why, and trying again works', (tester) async {
    usePhone(tester);
    final posts = FakePostRepository()..offline = true;
    await pumpYarn(tester, posts: posts);
    expect(find.textContaining("Can't reach Yarn"), findsOneWidget);

    posts.offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Nilesh'), findsOneWidget);

    posts.offline = true;
    await tester.tap(inFirstCard(find.byTooltip('Save')));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('an unsent comment is kept', (tester) async {
    usePhone(tester);
    final posts = FakePostRepository();
    await pumpYarn(tester, posts: posts);
    await tester.tap(find.text('Nilesh'));
    await tester.pumpAndSettle();
    posts.offline = true;
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.pump();
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
    expect(find.byType(CommentTile), findsNWidgets(3));
  });

  testWidgets('follows an author from their post, but not yourself', (
    tester,
  ) async {
    usePhone(tester);
    await pumpYarn(tester);
    await tester.tap(find.text('Nilesh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextButton, 'Following'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await openProfile(tester);
    await tester.dragUntilVisible(
      find.textContaining('New pair'),
      find.byType(ListView).hitTestable().first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('New pair'));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsOneWidget);
    expect(find.text('Follow'), findsNothing);
  });

  testWidgets('creates a post, without resending files after a failure', (
    tester,
  ) async {
    usePhone(tester);
    final posts = FakePostRepository();
    await pumpYarn(
      tester,
      posts: posts,
      mediaPicker: const FakeMediaPicker([
        AssetMedia('assets/images/skater.jpg'),
        AssetMedia('assets/videos/skate_jump.mp4'),
      ]),
    );
    await tester.tap(find.byTooltip('Create post'));
    await tester.pumpAndSettle();
    final post = find.widgetWithText(FilledButton, 'Post');
    bool enabled() => tester.widget<FilledButton>(post).enabled;

    expect(enabled(), isFalse);
    expect(find.text('Community'), findsNothing);
    await tester.enterText(find.byType(TextField), 'First light');
    await tester.tap(find.byTooltip('Add photos or videos'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove'), findsNWidgets(2));
    expect(enabled(), isTrue);

    posts.failCreating = true;
    await tester.tap(post);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(posts.uploads, hasLength(2));

    posts.failCreating = false;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(post);
    await tester.pumpAndSettle();
    expect(posts.uploads, hasLength(2));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(inFirstCard(find.text('First light')), findsOneWidget);
  });

  testWidgets('edits the profile, which shows everywhere', (tester) async {
    usePhone(tester);
    await pumpYarn(
      tester,
      mediaPicker: const FakeMediaPicker([
        AssetMedia('assets/images/skater.jpg'),
      ]),
    );
    await openProfile(tester);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    Future<void> save() async {
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    await tester.enterText(fields.first, ' ');
    await save();
    expect(find.text('Enter your name'), findsOneWidget);

    await tester.enterText(fields.first, 'Darlene Bee');
    await tester.enterText(fields.last, 'taken');
    await tester.tap(find.text('Change photo'));
    await tester.pumpAndSettle();
    await save();
    expect(find.text('That handle is taken'), findsOneWidget);

    await tester.enterText(fields.last, 'Dar_Bee');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await save();
    expect(find.byType(EditProfileScreen), findsNothing);
    expect(find.text('Darlene Bee'), findsOneWidget);
    expect(find.text('@dar_bee'), findsOneWidget);

    Finder photo(String asset) => find.byWidgetPredicate(
      (widget) => widget is Avatar && widget.source == asset,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(photo('assets/images/skater.jpg'), findsWidgets);

    await openProfile(tester);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();
    expect(find.text('Add a photo'), findsOneWidget);
    await save();
    expect(photo('assets/images/skater.jpg'), findsNothing);
  });

  testWidgets('deletes your own post, after asking', (tester) async {
    usePhone(tester);
    final posts = FakePostRepository();
    await pumpYarn(tester, posts: posts);
    await tester.tap(find.text('Nilesh'));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailsScreen), findsOneWidget);
    expect(find.byTooltip('Post menu'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await openProfile(tester);
    final text = find.textContaining('New pair');
    await tester.dragUntilVisible(
      text,
      find.byType(ListView).hitTestable().first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(text);
    await tester.pumpAndSettle();

    Future<void> answer(String button) async {
      await tester.tap(find.byTooltip('Post menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete post'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }

    await answer('Cancel');
    expect(posts.deletedIds, isEmpty);

    posts.offline = true;
    await answer('Delete');
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(PostDetailsScreen), findsOneWidget);

    posts.offline = false;
    await answer('Delete');
    expect(find.byType(PostDetailsScreen), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(posts.deletedIds, {'new-pair'});
    expect(text, findsNothing);
  });

  testWidgets('searches people and posts', (tester) async {
    usePhone(tester);
    await pumpYarn(tester);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Find your people'), findsOneWidget);

    Future<void> search(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    }

    await search('nobody');
    expect(find.text('Nobody found'), findsOneWidget);
    await search('kof');
    expect(find.widgetWithText(UserTile, 'Kofi'), findsOneWidget);
    expect(find.byType(UserTile), findsOneWidget);

    await search('PATAGONIA');
    await tester.tap(find.text('Posts'));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(PostCard, 'Nilesh').hitTestable(),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Find your people'), findsOneWidget);
  });

  testWidgets('finds someone, follows them and starts a chat', (tester) async {
    usePhone(tester);
    final messages = FakeMessageRepository();
    await pumpYarn(tester, messages: messages);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kofi');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(UserTile));
    await tester.pumpAndSettle();
    expect(find.byType(UserProfileScreen), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.text('41'), findsOneWidget);

    await tester.tap(find.text('Message'));
    await tester.pumpAndSettle();
    expect(find.text('Say hi to Kofi'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Nice laps');
    await tester.pump();
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.text('Nice laps'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);

    messages.offline = true;
    await tester.enterText(find.byType(TextField), 'Again?');
    await tester.pump();
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not sent'), findsOneWidget);
    messages.offline = false;
    await tester.tap(find.text('Again?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not sent'), findsNothing);

    // A reply arrives by itself.
    messages.receive(sample.kofi, 'Sunday!');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Sunday!'), findsOneWidget);
  });

  testWidgets('unread messages are counted until they are read', (
    tester,
  ) async {
    usePhone(tester);
    final messages = FakeMessageRepository()
      ..receive(sample.kofi, 'Hey')
      ..receive(sample.kofi, 'You around?');
    await pumpYarn(tester, messages: messages);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('2 unread'), findsOneWidget);

    await tester.tap(find.byTooltip('Messages'));
    await tester.pumpAndSettle();
    expect(find.text('You around?'), findsOneWidget);
    await tester.tap(find.text('Kofi'));
    await tester.pumpAndSettle();
    expect(find.text('Hey'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(UnreadBadge), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(UnreadBadge), findsNothing);
  });

  testWidgets('an empty inbox leads to a new chat', (tester) async {
    usePhone(tester);
    await pumpYarn(tester);
    await tester.tap(find.byTooltip('Messages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start a chat'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'amara');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(UserTile));
    await tester.pumpAndSettle();
    expect(find.text('Say hi to Amara'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('No messages yet'), findsOneWidget);
  });

  testWidgets("a post's author opens their profile, or your own", (
    tester,
  ) async {
    usePhone(tester);
    await pumpYarn(tester);
    await tester.tap(find.text('Nilesh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nilesh').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(UserProfileScreen), findsOneWidget);
  });

  for (final (width, scale) in [(320.0, 1.0), (320.0, 1.5), (393.0, 1.5)]) {
    // Overflow is reported as an exception, which fails the test.
    testWidgets('fits ${width}pt wide at ${scale}x text', (tester) async {
      usePhone(tester, width: width, scale: scale);
      final messages = FakeMessageRepository()
        ..receive(sample.kofi, 'A long message, to see how it wraps ' * 3);
      await pumpYarn(tester, messages: messages);
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
      await tester.pumpAndSettle();

      await openProfile(tester);
      await tester.drag(
        find.byType(ListView).hitTestable().first,
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(PostCard).hitTestable().last);
      await tester.pumpAndSettle();
      expect(find.byType(PostDetailsScreen), findsOneWidget);

      Future<void> backHome() async {
        while (find.byType(HomeScreen).hitTestable().evaluate().isEmpty) {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }
      }

      await backHome();
      for (final page in ['Create post', 'Search', 'Messages']) {
        await tester.tap(find.byTooltip(page));
        await tester.pumpAndSettle();
        await backHome();
      }
      await tester.tap(find.byTooltip('Messages'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kofi'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatScreen), findsOneWidget);
      await tester.tap(find.text('Kofi'));
      await tester.pumpAndSettle();
      expect(find.byType(UserProfileScreen), findsOneWidget);

      unawaited(
        confirmDanger(
          tester.element(find.byType(UserProfileScreen)),
          icon: Icons.delete,
          title: 'Delete this post?',
          message: "Its photos, videos and comments go too.",
          action: 'Delete',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
    });
  }
}
