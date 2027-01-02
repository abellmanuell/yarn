import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/conversation.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/time_ago.dart';
import 'package:yarn/ui/core/widgets/empty_state.dart';
import 'package:yarn/ui/core/widgets/page_frame.dart';
import 'package:yarn/ui/core/widgets/poll_while_visible.dart';
import 'package:yarn/ui/core/widgets/soft_icon_button.dart';
import 'package:yarn/ui/core/widgets/user_tile.dart';
import 'package:yarn/ui/messages/view_models/inbox_view_model.dart';
import 'package:yarn/ui/messages/widgets/unread_badge.dart';
import 'package:yarn/ui/post/widgets/post_list_view.dart';

/// Every conversation, most recently active first.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<InboxViewModel>();
    void newMessage() =>
        unawaited(Navigator.of(context).push(AppRoutes.newMessage()));

    return PageFrame(
      title: const Text('Messages'),
      trailing: SoftIconButton(
        icon: CupertinoIcons.square_pencil,
        tooltip: 'New message',
        onPressed: newMessage,
      ),
      child: PollWhileVisible(
        interval: const Duration(seconds: 10),
        onPoll: viewModel.refresh,
        child: _body(context, viewModel, newMessage),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    InboxViewModel viewModel,
    VoidCallback newMessage,
  ) {
    if (viewModel.error case final error?) {
      return Align(
        alignment: .topCenter,
        child: LoadProblem(error, onRetry: () => unawaited(viewModel.retry())),
      );
    }
    final conversations = viewModel.conversations;
    if (conversations == null) {
      return const Align(alignment: .topCenter, child: LoadProgress());
    }
    if (conversations.isEmpty) {
      return EmptyState(
        icon: CupertinoIcons.chat_bubble_2,
        title: 'No messages yet',
        message: 'Say hello to someone. Your conversations appear here.',
        action: FilledButton(
          onPressed: newMessage,
          child: const Text('Start a chat'),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 400) {
            unawaited(viewModel.loadMore());
          }
          return false;
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: .only(
            top: 4,
            bottom: MediaQuery.viewPaddingOf(context).bottom + 16,
          ),
          itemCount: conversations.length,
          itemBuilder: (_, index) => _ConversationTile(
            conversations[index],
            mine: viewModel.isMine(conversations[index]),
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile(this.conversation, {required this.mine});

  final Conversation conversation;

  /// Whether the current user sent the last message.
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final Conversation(:user, :lastMessage, :unreadCount) = conversation;
    final unread = unreadCount > 0;
    return UserTile(
      user,
      onTap: () => unawaited(Navigator.of(context).push(AppRoutes.chat(user))),
      subtitle: Text(
        // On one line, whatever was typed.
        '${mine ? 'You: ' : ''}${lastMessage.text.replaceAll('\n', ' ')}',
        style: unread
            ? const TextStyle(color: YarnColors.ink, fontWeight: .w600)
            : null,
      ),
      trailing: Column(
        crossAxisAlignment: .end,
        spacing: 6,
        children: [
          Text(
            timeAgo(lastMessage.createdAt),
            style: TextStyle(
              fontSize: 13,
              color: unread ? YarnColors.accent : YarnColors.muted,
            ),
          ),
          if (unread) UnreadBadge(unreadCount) else const SizedBox(height: 20),
        ],
      ),
    );
  }
}
