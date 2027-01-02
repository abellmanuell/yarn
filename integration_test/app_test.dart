import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:yarn/config/dependencies.dart';
import 'package:yarn/data/repositories/message_repository_remote.dart';
import 'package:yarn/data/services/api_client.dart';
import 'package:yarn/data/services/api_json.dart';
import 'package:yarn/data/services/session_store.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/main.dart';
import 'package:yarn/ui/core/widgets/app_image.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/core/widgets/user_tile.dart';
import 'package:yarn/ui/home/widgets/home_screen.dart';
import 'package:yarn/ui/messages/widgets/unread_badge.dart';
import 'package:yarn/ui/post/widgets/comments.dart';
import 'package:yarn/ui/post/widgets/post_card.dart';
import 'package:yarn/ui/post/widgets/post_details_screen.dart';

import '../test/support/fakes.dart';

/// Runs the real app against a real server, which must be running. Only the
/// photo picker is faked. Creates a new account each time.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Playing videos never settle, so this waits for something to appear.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    final end = DateTime.now().add(const Duration(seconds: 15));
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) fail('Timed out waiting for $finder');
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Lets a page transition finish.
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      YarnApp(
        key: UniqueKey(),
        await Dependencies.remote(
          mediaPicker: const FakeMediaPicker([
            AssetMedia('assets/images/skater.jpg'),
            AssetMedia('assets/videos/skate_jump.mp4'),
          ]),
        ),
      ),
    );
  }

  testWidgets(
    'sign up, post, react, comment, restart, edit, delete and sign out',
    (tester) async {
      final handle = 'e2e_${DateTime.now().millisecondsSinceEpoch}';
      final text = 'Hello from @$handle';
      final card = find.ancestor(
        of: find.text(text, findRichText: true),
        matching: find.byType(PostCard),
      );
      Finder inCard(Finder finder) =>
          find.descendant(of: card, matching: finder);

      // The keychain outlives the app.
      await const SessionStore().write(null);
      await start(tester);
      await waitFor(tester, find.text('Create an account'));
      await tester.tap(find.text('Create an account'));
      await tester.pump();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Ama Mensah');
      await tester.enterText(fields.at(1), handle);
      await tester.enterText(fields.at(2), '$handle@example.com');
      await tester.enterText(fields.at(3), 'correct horse');
      // The keyboard may cover the button.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Create account'));
      await waitFor(tester, find.byType(HomeScreen));

      await tester.tap(find.byTooltip('Create post'));
      await waitFor(tester, find.text('New post'));
      await tester.enterText(find.byType(TextField).first, text);
      await tester.tap(find.byTooltip('Add photos or videos'));
      await waitFor(tester, find.byTooltip('Remove'));
      await tester.tap(find.widgetWithText(FilledButton, 'Post'));
      await waitFor(tester, card);

      await tester.tap(inCard(find.text('0')).first);
      await waitFor(tester, inCard(find.text('❤️')));

      // The video plays from the server.
      await tester.tap(find.text(text, findRichText: true));
      await waitFor(tester, find.byType(PostDetailsScreen));
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await waitFor(tester, find.byType(VideoPlayer));
      expect(find.text("Can't play this video"), findsNothing);

      await tester.enterText(find.byType(TextField), 'First!');
      await tester.pump();
      await tester.tap(find.byTooltip('Send comment'));
      await waitFor(tester, find.byType(CommentTile));

      // Starting again stays signed in, and the server kept everything.
      await start(tester);
      await waitFor(tester, card);
      expect(inCard(find.text('❤️')), findsOneWidget);
      expect(inCard(find.text('1')), findsNWidgets(2));

      await tester.tap(find.bySemanticsLabel('Your profile'));
      await waitFor(tester, find.text('Mention'));
      await tester.tap(find.text('Mention'));
      await waitFor(tester, find.text(text, findRichText: true).hitTestable());

      await tester.tap(find.text('Edit'));
      await waitFor(tester, find.text('Edit profile'));
      await tester.enterText(find.byType(TextFormField).first, 'Ama Owusu');
      await tester.enterText(find.byType(TextFormField).last, '${handle}_2');
      await tester.tap(find.text('Add a photo'));
      await waitFor(tester, find.text('Change photo'));
      await tester.tap(find.text('Save'));
      await waitFor(tester, find.text('Ama Owusu'));
      expect(find.text('@${handle}_2'), findsOneWidget);
      await waitFor(
        tester,
        find.byWidgetPredicate(
          (widget) => widget is Avatar && isRemote(widget.source ?? ''),
        ),
      );

      await tester.tap(find.text(text, findRichText: true).hitTestable().first);
      await waitFor(tester, find.byTooltip('Post menu'));
      await tester.tap(find.byTooltip('Post menu'));
      await waitFor(tester, find.text('Delete post'));
      await tester.tap(find.text('Delete post'));
      await waitFor(tester, find.text('Delete this post?'));
      await tester.tap(find.text('Delete'));
      await waitFor(tester, find.text('Nobody has mentioned you yet'));
      expect(card, findsNothing);

      await tester.tap(find.byTooltip('Menu'));
      await waitFor(tester, find.text('Sign out'));
      await tester.tap(find.text('Sign out'));
      await waitFor(tester, find.text('Welcome back'));

      await start(tester);
      await waitFor(tester, find.text('Welcome back'));
    },
  );

  testWidgets('search for someone, message them and get a reply', (
    tester,
  ) async {
    final id = DateTime.now().millisecondsSinceEpoch;
    Future<(ApiClient, User)> signUp(String handle, String name) async {
      final api = ApiClient(
        baseUrl: const String.fromEnvironment(
          'API_URL',
          defaultValue: 'http://localhost:4000',
        ),
      );
      final json = await api.send(
        'POST',
        '/auth/register',
        body: {
          'name': name,
          'handle': handle,
          'email': '$handle@example.com',
          'password': 'correct horse',
        },
        authenticated: false,
      );
      api.tokens = tokensFromJson(json);
      return (api, userFromJson(json['user'] as Json));
    }

    final (_, me) = await signUp('me_$id', 'Ama Mensah');
    final (friendApi, friend) = await signUp('friend_$id', 'Kofi Boateng');
    final friendMessages = MessageRepositoryRemote(api: friendApi);

    await const SessionStore().write(null);
    await start(tester);
    await waitFor(tester, find.text('Welcome back'));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'me_$id@example.com');
    await tester.enterText(fields.at(1), 'correct horse');
    await tester.tap(find.text('Sign in'));
    await waitFor(tester, find.byType(HomeScreen));

    await tester.tap(find.byTooltip('Search'));
    await waitFor(tester, find.text('Find your people'));
    await tester.enterText(find.byType(TextField), '@friend_$id');
    await waitFor(tester, find.byType(UserTile));
    await tester.tap(find.byType(UserTile));
    await waitFor(tester, find.text('Message'));
    await tester.tap(find.text('Message'));
    await waitFor(tester, find.text('Say hi to Kofi'));
    await tester.enterText(find.byType(TextField), 'Hello there');
    await tester.pump();
    await tester.tap(find.byTooltip('Send message'));
    await waitFor(tester, find.text('Today'));

    final inbox = await friendMessages.fetchConversations();
    expect(inbox.items.single.user.id, me.id);
    expect(inbox.items.single.unreadCount, 1);

    // A reply shows by itself, and counts as read.
    await friendMessages.send(me, 'Hi Ama!');
    await waitFor(tester, find.text('Hi Ama!'));
    await start(tester);
    await waitFor(tester, find.byType(HomeScreen));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(UnreadBadge), findsNothing);

    await friendMessages.send(me, 'Are you there?');
    await tester.tap(find.byTooltip('Messages'));
    await waitFor(tester, find.text('Are you there?'));
    expect(find.text(friend.name), findsOneWidget);
    expect(find.byType(UnreadBadge), findsOneWidget);
  });
}
