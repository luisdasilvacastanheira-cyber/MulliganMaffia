import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../events/domain/entities/golf_event.dart';
import '../../../events/presentation/providers/event_providers.dart';
import '../../../polls/presentation/providers/poll_providers.dart';

/// Eerstvolgende speeldag voor de actieve groep (of null).
final nextEventProvider = Provider.family<GolfEvent?, String>((ref, groupId) {
  final events = ref.watch(upcomingEventsProvider(groupId)).valueOrNull ?? const [];
  return events.isEmpty ? null : events.first;
});

/// Aantal openstaande (actieve) polls.
final openPollCountProvider = Provider.family<int, String>((ref, groupId) {
  return (ref.watch(activePollsProvider(groupId)).valueOrNull ?? const []).length;
});
