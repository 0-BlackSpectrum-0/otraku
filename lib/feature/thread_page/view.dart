import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otraku/feature/forum/forum_top_bar.dart';
import 'package:otraku/feature/thread_page/provider.dart';
import 'package:otraku/feature/thread_page/widgets/item_list.dart';
import 'package:otraku/feature/persistence/provider.dart';
import 'package:otraku/util/paged_controller.dart';
import 'package:otraku/widget/layout/adaptive_scaffold.dart';
import 'package:otraku/widget/layout/top_bar.dart';
import 'package:otraku/widget/paged_view.dart';

class ThreadPageView extends ConsumerStatefulWidget {
  const ThreadPageView();

  @override
  ConsumerState<ThreadPageView> createState() => _ForumViewState();
}

class _ForumViewState extends ConsumerState<ThreadPageView> {
  late final _scrollCtrl = PagedController(
    loadMore: () => ref.read(threadPageProvider.notifier).fetch(),
  );

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      topBar: TopBar(trailing: const [ForumTopBarTrailingContent()]),
      child: ForumSubview(_scrollCtrl),
    );
  }
}

class ForumSubview extends StatelessWidget {
  const ForumSubview(this.scrollCtrl);
  final ScrollController scrollCtrl;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final options = ref.watch(persistenceProvider.select((s) => s.options));

        return PagedView(
          provider: threadPageProvider,
          scrollCtrl: scrollCtrl,
          onRefresh: (invalidate) => invalidate(threadPageProvider),
          onData: (data) => ThreadItemList(data.items, options.highContrast, options.analogClock),
        );
      },
    );
  }
}
