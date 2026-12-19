import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otraku/feature/activity/activities_filter_model.dart';
import 'package:otraku/feature/activity/activities_model.dart';
import 'package:otraku/feature/viewer/persistence_provider.dart';

final activitiesFilterProvider = NotifierProvider.autoDispose
    .family<ActivitiesFilterNotifier, ActivitiesFilter, ActivitiesTag>(
      ActivitiesFilterNotifier.new,
    );

class ActivitiesFilterNotifier extends Notifier<ActivitiesFilter> {
  ActivitiesFilterNotifier(this.arg);

  final ActivitiesTag arg;

  @override
  ActivitiesFilter build() => switch (arg) {
    HomeActivitiesTag _ => () {
      final filter = ref.watch(persistenceProvider.select((s) => s.homeActivitiesFilter));
      final loggedIn = ref.watch(viewerIdProvider) != null;
      return loggedIn ? filter : filter.copyWith(onFollowing: false);
    }(),
    UserActivitiesTag(:final userId) => UserActivitiesFilter(userId, ActivityType.values),
    MediaActivitiesTag(:final mediaId) =>
      ref
          .watch(persistenceProvider.select((s) => s.mediaActivitiesFilter))
          .copyWith(mediaId: mediaId, viewerId: (ref.watch(viewerIdProvider),)),
  };

  @override
  set state(ActivitiesFilter newState) {
    if (state == newState) return;

    switch (newState) {
      case HomeActivitiesFilter homeActivitiesFilter:
        final loggedIn = ref.read(viewerIdProvider) != null;
        ref
            .read(persistenceProvider.notifier)
            .setHomeActivitiesFilter(
              loggedIn ? homeActivitiesFilter : homeActivitiesFilter.copyWith(onFollowing: false),
            );
      case MediaActivitiesFilter mediaActivitiesFilter:
        ref.read(persistenceProvider.notifier).setMediaActivitiesFilter(mediaActivitiesFilter);
      case UserActivitiesFilter _:
        super.state = newState;
    }
  }
}
