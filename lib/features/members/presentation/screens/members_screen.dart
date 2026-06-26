import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../groups/domain/entities/membership.dart';
import '../../../groups/presentation/providers/group_providers.dart';
import '../providers/member_providers.dart';
import '../widgets/member_tile.dart';

class MembersScreen extends ConsumerWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupId = ref.watch(activeGroupIdProvider);
    if (groupId == null) {
      return const EmptyView(message: AppStrings.noGroups);
    }
    final isAdmin = ref.watch(isAdminProvider);
    final membersAsync = ref.watch(membersProvider(groupId));

    return Scaffold(
      body: membersAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (members) {
          if (members.isEmpty) {
            return const EmptyView(message: AppStrings.members);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: members.length,
            itemBuilder: (_, i) => MemberTile(member: members[i]),
          );
        },
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showAddMember(context, ref, groupId),
              icon: const Icon(Icons.person_add_alt),
              label: const Text(AppStrings.addMember),
            )
          : null,
    );
  }

  Future<void> _showAddMember(
      BuildContext context, WidgetRef ref, String groupId) async {
    final emailCtrl = TextEditingController();
    var role = MemberRole.member;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (ctx, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.addMember,
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 16),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: AppStrings.email),
                ),
                const SizedBox(height: 12),
                SegmentedButton<MemberRole>(
                  segments: const [
                    ButtonSegment(value: MemberRole.member, label: Text(AppStrings.member)),
                    ButtonSegment(value: MemberRole.admin, label: Text(AppStrings.admin)),
                  ],
                  selected: {role},
                  onSelectionChanged: (s) => setState(() => role = s.first),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    final error = await ref
                        .read(memberActionsProvider)
                        .addByEmail(groupId, emailCtrl.text, role);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (context.mounted && error != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(error)));
                    }
                  },
                  child: const Text(AppStrings.save),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
