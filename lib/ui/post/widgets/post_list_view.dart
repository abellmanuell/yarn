import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/post/view_models/post_list.dart';

/// Adds pull to refresh, and loading more near the end, to a scrolling [child]
/// that shows [list].
class PostListLoader extends StatelessWidget {
  const PostListLoader({
    super.key,
    required this.list,
    required this.onRefresh,
    required this.child,
  });

  final PostList list;
  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          // Ignores scrolling inside the list, such as through stories.
          if (notification.depth == 0 &&
              notification.metrics.extentAfter < 800) {
            unawaited(list.loadMore());
          }
          return false;
        },
        child: child,
      ),
    );
  }
}

/// What to show after the posts in [list]: progress, a problem, or that there
/// are none.
class PostListStatus extends StatelessWidget {
  const PostListStatus(this.list, {super.key, required this.emptyText});

  final PostList list;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final error = list.error;
    if (error != null) {
      return LoadProblem(error, onRetry: () => unawaited(list.retry()));
    }
    if (list.loading) return const LoadProgress();
    if (!list.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const .symmetric(horizontal: 32, vertical: 40),
      child: Text(
        emptyText,
        textAlign: .center,
        style: const TextStyle(fontSize: 15.5, color: YarnColors.muted),
      ),
    );
  }
}

class LoadProgress extends StatelessWidget {
  const LoadProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: .symmetric(vertical: 24),
      child: Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading'),
      ),
    );
  }
}

class LoadProblem extends StatelessWidget {
  const LoadProblem(this.message, {super.key, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          Text(
            message,
            textAlign: .center,
            style: const TextStyle(fontSize: 15.5, color: YarnColors.muted),
          ),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
