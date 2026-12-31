import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otraku/feature/activity_page/filter/view.dart';
import 'package:otraku/feature/activity_page/model.dart';
import 'package:otraku/localizations/gen.dart';

class FeedFilterFloatingAction extends StatelessWidget {
  const FeedFilterFloatingAction(this.ref, this.tag) : super(key: const Key('feedFilter'));
  final WidgetRef ref;
  final ActivitiesTag tag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FloatingActionButton(
      heroTag: 'feedFilterFab-${tag.toQueryParam()}',
      tooltip: l10n.filter,
      onPressed: () => showActivityFilterSheet(context, ref, tag),
      child: const Icon(Ionicons.funnel_outline),
    );
  }
}
