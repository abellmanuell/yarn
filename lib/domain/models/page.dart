/// Part of a longer list.
class Page<T> {
  const Page(this.items, {this.nextCursor});

  final List<T> items;

  /// Asks for the next page. Null on the last one.
  final String? nextCursor;
}
