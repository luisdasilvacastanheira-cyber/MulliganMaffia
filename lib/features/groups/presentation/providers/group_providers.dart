import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/group.dart';
import '../../domain/entities/membership.dart';

/// Expliciete groepskeuze van de gebruiker tijdens deze sessie.
/// Wordt ook persistent opgeslagen bij het profiel (lastSelectedGroupId).
class SelectedGroupNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  Future<void> select(String groupId) async {
    state = groupId;
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user != null) {
      await ref
          .read(authRepositoryProvider)
          .setLastSelectedGroup(user.id, groupId);
    }
  }

  void clear() => state = null;
}

final selectedGroupOverrideProvider =
    NotifierProvider<SelectedGroupNotifier, String?>(SelectedGroupNotifier.new);

/// De actieve groep: expliciete keuze óf de laatst opgeslagen groep van de user.
final activeGroupIdProvider = Provider<String?>((ref) {
  final override = ref.watch(selectedGroupOverrideProvider);
  if (override != null) return override;
  return ref.watch(currentUserProvider).valueOrNull?.lastSelectedGroupId;
});

/// Groepen waarvan de ingelogde gebruiker lid is.
final userGroupsProvider = StreamProvider<List<Group>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value(const []);
  return ref.watch(groupRepositoryProvider).watchUserGroups(user.id);
});

/// Actieve groep als entity.
final activeGroupProvider = Provider<Group?>((ref) {
  final id = ref.watch(activeGroupIdProvider);
  final groups = ref.watch(userGroupsProvider).valueOrNull ?? const [];
  for (final g in groups) {
    if (g.id == id) return g;
  }
  return null;
});

final groupMemberCountProvider =
    StreamProvider.family<int, String>((ref, groupId) {
  return ref.watch(groupRepositoryProvider).watchMemberCount(groupId);
});

/// Membership (rol) van de huidige gebruiker in de actieve groep.
final currentMembershipProvider = StreamProvider<Membership?>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  final groupId = ref.watch(activeGroupIdProvider);
  if (user == null || groupId == null) return Stream.value(null);
  return ref.watch(groupRepositoryProvider).watchMembership(groupId, user.id);
});

/// Is de huidige gebruiker admin in de actieve groep?
final isAdminProvider = Provider<bool>((ref) {
  final m = ref.watch(currentMembershipProvider).valueOrNull;
  return m?.role.isAdmin ?? false;
});
