import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../groups/domain/entities/membership.dart';
import '../../domain/entities/member.dart';

final membersProvider =
    StreamProvider.family<List<Member>, String>((ref, groupId) {
  return ref.watch(memberRepositoryProvider).watchMembers(groupId);
});

final memberActionsProvider = Provider((ref) => MemberActions(ref));

class MemberActions {
  MemberActions(this._ref);
  final Ref _ref;

  Future<String?> addByEmail(String groupId, String email, MemberRole role) async {
    final result = await _ref.read(memberRepositoryProvider).addMemberByEmail(
          groupId: groupId,
          email: email,
          role: role,
        );
    return result.failureOrNull?.message;
  }
}
