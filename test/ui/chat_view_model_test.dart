import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yarn/data/services/sample_data.dart';
import 'package:yarn/domain/models/message.dart';
import 'package:yarn/domain/models/page.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/ui/messages/view_models/chat_view_model.dart';

import '../support/fakes.dart';

/// Answers from [pages], and waits for [hold] before sending.
class _PagedMessages extends FakeMessageRepository {
  Map<String?, Page<Message>> pages = {};
  Completer<void>? hold;
  Completer<void>? holdFetch;

  @override
  Future<Page<Message>> fetchMessages(User user, {String? cursor}) async {
    final page = pages[cursor]!;
    await holdFetch?.future;
    return page;
  }

  @override
  Future<Message> send(User user, String text) async {
    await hold?.future;
    return super.send(user, text);
  }
}

Message _message(String id) =>
    Message(id: id, senderId: kofi.id, createdAt: DateTime(2027), text: id);

void main() {
  late _PagedMessages repository;
  late ChatViewModel chat;
  List<String> texts() => [for (final message in chat.messages) message.text];

  setUp(() {
    repository = _PagedMessages();
    chat = ChatViewModel(messageRepository: repository, user: kofi);
    addTearDown(chat.dispose);
    addTearDown(repository.dispose);
  });

  test('refreshing keeps older messages, unless there may be a gap', () async {
    repository.pages = {
      null: Page([_message('c'), _message('b')], nextCursor: 'older'),
      'older': Page([_message('a')]),
    };
    await chat.refresh();
    expect(chat.hasOlder, isTrue);
    await chat.loadOlder();
    expect(texts(), ['c', 'b', 'a']);
    expect(chat.hasOlder, isFalse);

    repository.pages[null] = Page([
      _message('d'),
      _message('c'),
    ], nextCursor: 'x');
    await chat.refresh();
    expect(texts(), ['d', 'c', 'b', 'a']);
    expect(chat.hasOlder, isFalse);

    repository.pages[null] = Page([_message('z')], nextCursor: 'y');
    await chat.refresh();
    expect(texts(), ['z']);
    expect(chat.hasOlder, isTrue);
  });

  test('a refresh that overlaps a send never hides or repeats it', () async {
    repository.pages = {
      null: Page([_message('a')]),
    };
    await chat.refresh();

    repository.holdFetch = Completer();
    final refresh = chat.refresh();
    chat.send(' hello ');
    expect(chat.outgoing.single.text, 'hello');
    await pumpEventQueue();
    expect(chat.outgoing, isEmpty);
    repository.holdFetch!.complete();
    await refresh;
    expect(texts(), ['hello', 'a']);

    chat.send('  ');
    expect(chat.outgoing, isEmpty);
  });

  test('messages are sent in order, and a failed one can be resent', () async {
    repository.hold = Completer();
    chat
      ..send('one')
      ..send('two');
    await pumpEventQueue();
    expect(chat.outgoing, hasLength(2));
    repository.hold!.complete();
    await pumpEventQueue();
    expect(texts(), ['two', 'one']);

    repository.offline = true;
    chat.send('three');
    await pumpEventQueue();
    expect(chat.outgoing.single.failed, isTrue);
    repository.offline = false;
    chat.resend(chat.outgoing.single);
    await pumpEventQueue();
    expect(chat.outgoing, isEmpty);
    expect(texts(), ['three', 'two', 'one']);
  });
}
