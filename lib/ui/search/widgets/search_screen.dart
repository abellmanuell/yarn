import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/domain/models/user.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/empty_state.dart';
import 'package:yarn/ui/core/widgets/page_frame.dart';
import 'package:yarn/ui/core/widgets/segmented_tabs.dart';
import 'package:yarn/ui/core/widgets/user_tile.dart';
import 'package:yarn/ui/post/widgets/post_card.dart';
import 'package:yarn/ui/post/widgets/post_list_view.dart';
import 'package:yarn/ui/search/view_models/search_view_model.dart';

/// Finds people and posts, or someone to message.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.toMessage = false});

  /// Whether to look only for people, and open a chat with the one chosen.
  final bool toMessage;

  void _open(BuildContext context, User user) {
    final navigator = Navigator.of(context);
    unawaited(
      toMessage
          ? navigator.pushReplacement(AppRoutes.chat(user))
          : navigator.push(AppRoutes.userProfile(user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SearchViewModel>();

    return PageFrame(
      title: _SearchField(
        hint: toMessage ? 'Who do you want to message?' : 'Search Yarn',
      ),
      wideTitle: true,
      child: Column(
        children: [
          if (!toMessage)
            Padding(
              padding: const .fromLTRB(pageMargin, 4, pageMargin, 8),
              child: SegmentedTabs<SearchTab>(
                tabs: const [
                  (
                    value: .people,
                    icon: CupertinoIcons.person_2,
                    label: 'People',
                  ),
                  (value: .posts, icon: Icons.window_outlined, label: 'Posts'),
                ],
                selected: viewModel.tab,
                onSelect: viewModel.selectTab,
              ),
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: quick,
              child: viewModel.query.isEmpty
                  ? EmptyState(
                      icon: CupertinoIcons.search,
                      title: toMessage ? 'New message' : 'Find your people',
                      message: toMessage
                          ? 'Search for someone by name or @handle.'
                          : 'Search for people by name or @handle, and for '
                                'posts by what they say.',
                    )
                  : switch (viewModel.tab) {
                      .people => _people(context, viewModel),
                      .posts => _posts(context, viewModel),
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _people(BuildContext context, SearchViewModel viewModel) {
    const key = ValueKey(SearchTab.people);
    if (viewModel.error case final error?) {
      return Align(
        key: key,
        alignment: .topCenter,
        child: LoadProblem(error, onRetry: () => unawaited(viewModel.search())),
      );
    }
    final people = viewModel.people;
    if (people == null) {
      return const Align(
        key: key,
        alignment: .topCenter,
        child: LoadProgress(),
      );
    }
    if (people.isEmpty) {
      return const EmptyState(
        key: key,
        icon: CupertinoIcons.person_2,
        title: 'Nobody found',
        message: 'Check the spelling, or try part of their name.',
      );
    }
    return ListView.builder(
      key: key,
      keyboardDismissBehavior: .onDrag,
      padding: .only(bottom: MediaQuery.viewPaddingOf(context).bottom + 16),
      itemCount: people.length,
      itemBuilder: (_, index) => UserTile(
        people[index],
        onTap: () => _open(context, people[index]),
        trailing: Icon(
          toMessage ? CupertinoIcons.chat_bubble : CupertinoIcons.chevron_right,
          size: toMessage ? 20 : 16,
          color: YarnColors.muted,
        ),
      ),
    );
  }

  Widget _posts(BuildContext context, SearchViewModel viewModel) {
    const key = ValueKey(SearchTab.posts);
    final list = viewModel.posts;
    if (list == null) {
      return const Align(
        key: key,
        alignment: .topCenter,
        child: LoadProgress(),
      );
    }
    return PostListLoader(
      key: key,
      list: list,
      onRefresh: list.refresh,
      child: ListView(
        keyboardDismissBehavior: .onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: .fromLTRB(
          10,
          4,
          10,
          MediaQuery.viewPaddingOf(context).bottom + 16,
        ),
        children: [
          for (final post in list.posts)
            Padding(padding: const .only(bottom: 10), child: PostCard(post)),
          PostListStatus(list, emptyText: 'No posts say that yet'),
        ],
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.hint});

  final String hint;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    context.read<SearchViewModel>().query = '';
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<SearchViewModel>();
    return TextField(
      controller: _text,
      autofocus: true,
      autocorrect: false,
      textInputAction: .search,
      maxLength: SearchViewModel.maxLength,
      onChanged: (text) => viewModel.query = text,
      onSubmitted: (_) => unawaited(viewModel.search()),
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        counterText: '',
        hintText: widget.hint,
        hintMaxLines: 1,
        hintStyle: const TextStyle(color: YarnColors.muted),
        filled: true,
        fillColor: YarnColors.soft,
        isDense: true,
        contentPadding: const .symmetric(vertical: 12),
        prefixIcon: const Icon(
          CupertinoIcons.search,
          size: 20,
          color: YarnColors.muted,
        ),
        suffixIcon: ValueListenableBuilder(
          valueListenable: _text,
          builder: (_, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear',
                  onPressed: _clear,
                  color: YarnColors.muted,
                  icon: const Icon(CupertinoIcons.xmark_circle_fill, size: 18),
                ),
        ),
        border: OutlineInputBorder(
          borderRadius: .circular(22),
          borderSide: .none,
        ),
      ),
    );
  }
}
