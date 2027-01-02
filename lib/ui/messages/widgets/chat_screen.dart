import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/message.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/time_ago.dart';
import 'package:yarn/ui/core/widgets/avatar.dart';
import 'package:yarn/ui/core/widgets/composer.dart';
import 'package:yarn/ui/core/widgets/empty_state.dart';
import 'package:yarn/ui/core/widgets/page_frame.dart';
import 'package:yarn/ui/core/widgets/poll_while_visible.dart';
import 'package:yarn/ui/messages/view_models/chat_view_model.dart';
import 'package:yarn/ui/post/widgets/post_list_view.dart';

/// Messages with one person.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ChatViewModel>();

    return PageFrame(
      title: _Title(viewModel.user),
      child: PollWhileVisible(
        // The server can't push messages yet.
        interval: const Duration(seconds: 3),
        onPoll: viewModel.refresh,
        child: Column(
          children: [
            Expanded(child: _body(viewModel)),
            Composer(
              hint: 'Message',
              sendLabel: 'Send message',
              maxLength: 2000,
              onSend: (text) {
                viewModel.send(text);
                return true;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(ChatViewModel viewModel) {
    final ChatViewModel(:messages, :outgoing, :user) = viewModel;
    if (messages.isEmpty && outgoing.isEmpty) {
      if (viewModel.error case final error?) {
        return Align(
          alignment: .topCenter,
          child: LoadProblem(
            error,
            onRetry: () => unawaited(viewModel.retry()),
          ),
        );
      }
      if (!viewModel.loaded) {
        return const Align(alignment: .topCenter, child: LoadProgress());
      }
      return EmptyState(
        icon: CupertinoIcons.hand_raised,
        title: 'Say hi to ${user.firstName}',
        message: 'This is the start of your conversation.',
      );
    }
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 600) {
          unawaited(viewModel.loadOlder());
        }
        return false;
      },
      // Reversed, so it starts and stays at the newest message.
      child: ListView.builder(
        reverse: true,
        keyboardDismissBehavior: .onDrag,
        padding: const .symmetric(horizontal: pageMargin, vertical: 12),
        itemCount: outgoing.length + messages.length,
        itemBuilder: (_, index) {
          if (index < outgoing.length) {
            final message = outgoing[outgoing.length - 1 - index];
            return _Bubble.outgoing(
              message,
              onResend: () => viewModel.resend(message),
            );
          }
          return _message(viewModel, index - outgoing.length);
        },
      ),
    );
  }

  Widget _message(ChatViewModel viewModel, int index) {
    final messages = viewModel.messages;
    final message = messages[index];
    final older = messages.elementAtOrNull(index + 1);
    final newer = index == 0 ? null : messages[index - 1];
    // The time goes under the last of several sent together.
    final ends =
        newer == null ||
        newer.senderId != message.senderId ||
        newer.createdAt.difference(message.createdAt).inMinutes >= 5;
    return Column(
      key: ValueKey(message.id),
      crossAxisAlignment: .stretch,
      children: [
        if (older == null && !viewModel.hasOlder ||
            older != null && !isSameDay(older.createdAt, message.createdAt))
          Padding(
            padding: const .symmetric(vertical: 14),
            child: Text(
              dayLabel(message.createdAt),
              textAlign: .center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: .w600,
                color: YarnColors.muted,
              ),
            ),
          ),
        _Bubble.sent(message, mine: viewModel.isMine(message), showTime: ends),
      ],
    );
  }
}

/// Who the chat is with. Tapping it opens their profile.
class _Title extends StatelessWidget {
  const _Title(this.user);

  final User user;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: .circular(22),
        onTap: () =>
            unawaited(Navigator.of(context).push(AppRoutes.userProfile(user))),
        child: Padding(
          padding: const .symmetric(horizontal: 6, vertical: 4),
          child: Row(
            mainAxisAlignment: .center,
            spacing: 9,
            children: [
              Avatar(user.avatar, size: 36),
              Flexible(child: Text(user.name)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  _Bubble.sent(Message message, {required this.mine, required bool showTime})
    : text = message.text,
      note = showTime ? clockTime(message.createdAt) : null,
      failed = false,
      pending = false,
      onTap = null;

  _Bubble.outgoing(OutgoingMessage message, {required VoidCallback onResend})
    : text = message.text,
      mine = true,
      failed = message.failed,
      pending = !message.failed,
      note = message.failed ? 'Not sent. Tap to try again' : 'Sending…',
      onTap = message.failed ? onResend : null;

  final String text;
  final bool mine;
  final bool failed;
  final bool pending;

  /// Shown underneath.
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const round = Radius.circular(20);
    const tail = Radius.circular(6);
    return Align(
      alignment: mine ? .centerRight : .centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.8,
        child: Column(
          crossAxisAlignment: mine ? .end : .start,
          children: [
            GestureDetector(
              onTap: onTap,
              child: AnimatedOpacity(
                duration: quick,
                opacity: pending ? 0.6 : 1,
                child: Container(
                  padding: const .symmetric(horizontal: 15, vertical: 10),
                  decoration: BoxDecoration(
                    color: failed
                        ? YarnColors.dangerTint
                        : mine
                        ? YarnColors.accent
                        : YarnColors.soft,
                    borderRadius: .only(
                      topLeft: round,
                      topRight: round,
                      bottomLeft: mine ? round : tail,
                      bottomRight: mine ? tail : round,
                    ),
                  ),
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.35,
                      color: mine && !failed
                          ? YarnColors.onAccent
                          : YarnColors.ink,
                    ),
                  ),
                ),
              ),
            ),
            if (note case final note?)
              Padding(
                padding: const .fromLTRB(6, 4, 6, 8),
                child: Text(
                  note,
                  style: TextStyle(
                    fontSize: 12,
                    color: failed ? YarnColors.danger : YarnColors.muted,
                  ),
                ),
              )
            else
              const SizedBox(height: 3),
          ],
        ),
      ),
    );
  }
}
