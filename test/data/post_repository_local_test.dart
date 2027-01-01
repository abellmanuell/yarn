import 'package:flutter_test/flutter_test.dart';
import 'package:yarn/data/repositories/post_repository_local.dart';
import 'package:yarn/domain/models/comment.dart';

void main() {
  test('changes apply to one post only and notify', () {
    final repository = PostRepositoryLocal();
    addTearDown(repository.dispose);
    var notified = 0;
    repository.addListener(() => notified++);
    final [post, other] = repository.feedPosts(.following);
    final comment = Comment(author: post.author, age: 'now', text: 'Hi');

    repository.setReaction(post, '🔥');
    repository.setSaved(post, saved: true);
    repository.addComment(post, comment);

    expect(notified, 3);
    expect(repository.reactionTo(post), '🔥');
    expect(repository.reactionCount(post), post.reactions + 1);
    expect(repository.isSaved(post), isTrue);
    expect(repository.commentsOn(post), [...post.comments, comment]);

    expect(repository.reactionTo(other), isNull);
    expect(repository.reactionCount(other), other.reactions);
    expect(repository.isSaved(other), isFalse);
    expect(repository.commentsOn(other), other.comments);
  });
}
